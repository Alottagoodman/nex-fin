from __future__ import annotations

import hashlib
import ipaddress
import json
import os
import socket
from pathlib import Path
from typing import Any, Dict, List, Optional, Union
from urllib.parse import urlparse

from .models import FeedIngressReceipt, FeedProvider, FeedQueryParams, ProviderStatus

try:
    from curl_cffi import requests as cffi_requests
    _CURL_OK = True
except ImportError:
    cffi_requests = None  # type: ignore[assignment]
    _CURL_OK = False

_PROVIDER_ENV_MAP: Dict[FeedProvider, str] = {
    FeedProvider.SEC_EDGAR: "SEC_EDGAR_USER_AGENT",
    FeedProvider.POLYGON: "POLYGON_API_KEY",
    FeedProvider.DATABENTO: "DATABENTO_API_KEY",
    FeedProvider.BLOOMBERG: "BLPAPI_HOST",
    FeedProvider.LOCAL_PARQUET: "NEX_FIN_DATA_DIR",
}

def discover_available_providers() -> List[ProviderStatus]:
    return [
        ProviderStatus(provider=prov, configured=bool(os.getenv(env_var)), env_var=env_var)
        for prov, env_var in _PROVIDER_ENV_MAP.items()
    ]

def _validate_public_https_url(raw_url: str) -> str:
    parsed = urlparse(raw_url)
    if parsed.scheme != "https" or not parsed.hostname:
        raise ValueError(f"SSRF_BLOCKED: Only public HTTPS URLs allowed, got {raw_url!r}")
    infos = socket.getaddrinfo(parsed.hostname, 443, type=socket.SOCK_STREAM)
    for info in infos:
        ip_obj = ipaddress.ip_address(info[4][0])
        if ip_obj.is_private or ip_obj.is_loopback or ip_obj.is_link_local or ip_obj.is_reserved or ip_obj.is_multicast:
            raise ValueError(f"SSRF_BLOCKED: Target resolves to non-public IP {ip_obj}")
    return raw_url

def _build_provider_request(provider: FeedProvider, symbol: str, params: Dict[str, Any]) -> tuple[str, Dict[str, str]]:
    sym = symbol.strip().upper()
    if provider == FeedProvider.SEC_EDGAR:
        ua = os.getenv("SEC_EDGAR_USER_AGENT")
        if not ua:
            raise PermissionError("SEC_EDGAR_USER_AGENT not configured in environment.")
        cik = str(params.get("cik") or sym).zfill(10)
        return f"https://data.sec.gov/api/xbrl/companyfacts/CIK{cik}.json", {"User-Agent": ua}
    if provider == FeedProvider.POLYGON:
        key = os.getenv("POLYGON_API_KEY")
        if not key:
            raise PermissionError("POLYGON_API_KEY not configured in environment.")
        start = params.get("start_date") or "2025-01-01"
        end = params.get("end_date") or "2025-12-31"
        return (
            f"https://api.polygon.io/v2/aggs/ticker/{sym}/range/1/day/{start}/{end}",
            {"Authorization": f"Bearer {key}"},
        )
    raise NotImplementedError(f"Live HTTP ingress for {provider.value} requires its native SDK adapter.")

def fetch_financial_feed(
    provider: FeedProvider,
    symbol: str,
    params: Optional[Union[FeedQueryParams, Dict[str, Any]]] = None,
    vfs: Any = None,
    vfs_target: Optional[str] = None,
) -> FeedIngressReceipt:
    req_params: Dict[str, Any] = (
        params.model_dump() if isinstance(params, FeedQueryParams) else dict(params or {})
    )
    target_path = vfs_target or f"feeds/{provider.value}_{symbol.lower()}.json"
    if provider == FeedProvider.LOCAL_PARQUET:
        local_file = Path(str(req_params["path"])).expanduser().resolve()
        raw_bytes = local_file.read_bytes()
        digest = hashlib.sha256(raw_bytes).hexdigest()
        if vfs is not None:
            vfs.write(target_path, raw_bytes)
        return FeedIngressReceipt(
            status="SUCCESS",
            provider=provider,
            vfs_path=target_path,
            sha256_digest=digest,
            rows_ingested=int(req_params.get("rows_hint") or 0),
            columns=list(req_params.get("columns_hint") or []),
            error_detail=None,
        )

    url, headers = _build_provider_request(provider, symbol, req_params)
    _validate_public_https_url(url)
    if not _CURL_OK:
        return FeedIngressReceipt(
            status="UNAVAILABLE",
            provider=provider,
            vfs_path=target_path,
            sha256_digest="0" * 64,
            rows_ingested=0,
            columns=[],
            error_detail="curl_cffi not installed; install nex-fin[full] for live HTTPS ingress.",
        )

    resp = cffi_requests.get(url, headers=headers, timeout=15.0, allow_redirects=False)
    resp.raise_for_status()
    payload_bytes = resp.content[: 32 * 1024 * 1024]
    digest = hashlib.sha256(payload_bytes).hexdigest()
    if vfs is not None:
        vfs.write(target_path, payload_bytes)
    parsed = json.loads(payload_bytes.decode("utf-8"))
    rows = parsed.get("results", []) if isinstance(parsed, dict) else []
    cols = sorted(rows[0].keys()) if rows and isinstance(rows[0], dict) else sorted(parsed.keys()) if isinstance(parsed, dict) else []
    return FeedIngressReceipt(
        status="SUCCESS",
        provider=provider,
        vfs_path=target_path,
        sha256_digest=digest,
        rows_ingested=len(rows),
        columns=cols,
        error_detail=None,
    )