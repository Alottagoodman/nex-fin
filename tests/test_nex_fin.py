from __future__ import annotations

import os
from datetime import date
import pytest

from nex_fin_components.models import (
    DayCountConvention,
    FeedProvider,
    FinancialConventionSpec,
    ISO4217Currency,
    PriceBasis,
    ScaleFactor,
)
from nex_fin_components.convention_guard import (
    assert_pit_causal_order,
    reconcile_currency_scale,
    year_fraction,
)
from nex_fin_components.feed_ingress import (
    _validate_public_https_url,
    discover_available_providers,
    fetch_financial_feed,
)

def test_01_dpv2_strict_schema_zero_defaults():
    schema = FinancialConventionSpec.model_json_schema()
    assert schema["additionalProperties"] is False
    assert set(schema["required"]) == {"day_count", "price_basis", "currency", "scale"}

def test_02_day_count_conventions():
    d1, d2 = date(2026, 1, 1), date(2026, 7, 1)
    assert pytest.approx(year_fraction(d1, d2, DayCountConvention.ACT_360), rel=1e-6) == 181 / 360.0
    assert pytest.approx(year_fraction(d1, d2, DayCountConvention.ACT_365F), rel=1e-6) == 181 / 365.0
    assert pytest.approx(year_fraction(d1, d2, DayCountConvention.THIRTY_360), rel=1e-6) == 180 / 360.0

def test_03_currency_and_scale_homogeneity():
    res = reconcile_currency_scale(4500.0, ISO4217Currency.USD, ScaleFactor.CENTS, ISO4217Currency.USD, ScaleFactor.UNITS)
    assert res.converted_value == pytest.approx(45.0)
    with pytest.raises(ValueError, match="UNSAT_CURRENCY_MISMATCH"):
        reconcile_currency_scale(100.0, ISO4217Currency.USD, ScaleFactor.UNITS, ISO4217Currency.EUR, ScaleFactor.UNITS)
    fx = reconcile_currency_scale(100.0, ISO4217Currency.EUR, ScaleFactor.UNITS, ISO4217Currency.USD, ScaleFactor.UNITS, fx_rate=1.10)
    assert fx.converted_value == pytest.approx(110.0)

def test_04_pit_causal_lookahead_gate():
    clean_rows = [{"symbol": "NVDA", "knowledge_ts": "2026-01-10T16:00:00Z"}]
    receipt = assert_pit_causal_order(clean_rows, as_of_iso="2026-01-15T00:00:00Z")
    assert receipt.status == "PASS" and receipt.violations_found == 0

    leaky_rows = [{"symbol": "NVDA", "knowledge_ts": "2026-02-28T16:00:00Z"}]
    with pytest.raises(ValueError, match="LOOKAHEAD_VIOLATION"):
        assert_pit_causal_order(leaky_rows, as_of_iso="2026-01-15T00:00:00Z")

def test_05_ssrf_and_secret_isolation(monkeypatch):
    with pytest.raises(ValueError, match="SSRF_BLOCKED"):
        _validate_public_https_url("http://127.0.0.1:8080/secret")
    monkeypatch.setenv("POLYGON_API_KEY", "SUPER_SECRET_KEY_123")
    providers = discover_available_providers()
    poly = next(p for p in providers if p.provider == FeedProvider.POLYGON)
    assert poly.configured is True
    assert "SUPER_SECRET_KEY_123" not in poly.model_dump_json()

def test_06_local_vfs_ingress(tmp_path):
    sample = tmp_path / "prices.json"
    sample.write_text('{"symbol": "AAPL", "close": 210.5}', encoding="utf-8")
    receipt = fetch_financial_feed(
        FeedProvider.LOCAL_PARQUET,
        "AAPL",
        params={"path": str(sample), "rows_hint": 1, "columns_hint": ["symbol", "close"]},
    )
    assert receipt.status == "SUCCESS"
    assert len(receipt.sha256_digest) == 64

def test_07_matrix_expectation():
    if os.getenv("NEX_FIN_EXPECT_FULL") == "1":
        import duckdb  # noqa: F401
        import pyarrow  # noqa: F401

def test_08_live_airgap_and_avail_integration(tmp_path):
    nex_airgap = pytest.importorskip("nex_airgap")
    nex_avail = pytest.importorskip("nex_avail")

    vfs = nex_airgap.AirgapVFS()
    sample = tmp_path / "nvda_pit.json"
    sample.write_text('{"symbol": "NVDA", "close": 142.50}', encoding="utf-8")

    receipt = fetch_financial_feed(
        FeedProvider.LOCAL_PARQUET,
        "NVDA",
        params={"path": str(sample), "rows_hint": 1, "columns_hint": ["symbol", "close"]},
        vfs=vfs,
        vfs_target="feeds/nvda_pit.json",
    )
    assert receipt.status == "SUCCESS"
    assert "feeds/nvda_pit.json" in vfs.list_files().files

    registry = nex_avail.project(
        "nex_fin",
        include=["year_fraction", "reconcile_currency_scale", "assert_pit_causal_order"],
    )
    specs = registry.to_openai_specs()
    assert len(specs) == 3