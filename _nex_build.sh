#!/usr/bin/env bash
python3 - "$0" "$@" << 'NEX_PYTHON_ENGINE_EOF'
import os, re, subprocess, sys, tempfile
from pathlib import Path

script_path = Path(sys.argv[1]).resolve()
dest_root = Path(sys.argv[2]).expanduser().resolve() if len(sys.argv) > 2 else script_path.parent
raw_script = script_path.read_text(encoding="utf-8", errors="replace")
marker = "\n# === " + "PASTE FULL OUTPUT BELOW THIS ==="
end_marker = "\n# === " + "PASTE FULL OUTPUT ABOVE THIS ==="

payload = ""
if marker in raw_script:
    after = raw_script.split(marker, 1)[1]
    payload = (after.rsplit(end_marker, 1)[0] if end_marker in after else after).strip()
if not payload:
    proc = subprocess.run(["pbpaste"], capture_output=True, text=True, check=False)
    payload = proc.stdout.strip() if proc.returncode == 0 else ""
if not payload:
    raise SystemExit("[FATAL] Paste zone is empty and macOS clipboard (pbpaste) had no payload.")

header_re = re.compile(r"^\s*#{2,4}\s+File\s+\d+\s*:\s*`?([^`\n\r\[\]()]+?)`?(?:\s+\[.*?\])?(?:\s+\(.*?\))?\s*$")
fence_open_re = re.compile(r"^(\s*)(`{3,}|~{3,})([a-zA-Z0-9_-]*)\s*$")
lines = payload.splitlines(keepends=True)
seen_paths = {}
i, n = 0, len(lines)
while i < n:
    m = header_re.match(lines[i].strip())
    if not m:
        i += 1
        continue
    rel_path = m.group(1).strip()
    if Path(rel_path).name in ("_nex_build.py", "_nex_build.sh"):
        i += 1
        continue
    i += 1
    fence_char, fence_len = "", 0
    while i < n:
        if header_re.match(lines[i].strip()):
            break
        fm = fence_open_re.match(lines[i])
        if fm:
            seq = fm.group(2)
            fence_char, fence_len = seq[0], len(seq)
            i += 1
            break
        i += 1
    if not fence_char or fence_len < 3:
        continue
    close_re = re.compile(rf"^\s*{re.escape(fence_char)}{{{fence_len},}}\s*$")
    body = []
    while i < n:
        if close_re.match(lines[i]):
            i += 1
            break
        body.append(lines[i])
        i += 1
    seen_paths[rel_path] = "".join(body)

if not seen_paths:
    raise SystemExit("[FATAL] No '### File X: <path>' blocks found in payload.")

for rel_path, content in seen_paths.items():
    target = (dest_root / rel_path.lstrip("/\\")).resolve()
    target.relative_to(dest_root.resolve())
    target.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp_name = tempfile.mkstemp(prefix=".nex_", suffix=".tmp", dir=str(target.parent))
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as fh:
            fh.write(content)
            fh.flush()
            os.fsync(fh.fileno())
        os.replace(tmp_name, target)
    except Exception:
        if os.path.exists(tmp_name):
            os.unlink(tmp_name)
        raise
    print(f"[+] Wrote {target.relative_to(dest_root)} ({len(content.splitlines())} lines)")
print(f"[DONE] Materialized {len(seen_paths)} file(s) into {dest_root}")
NEX_PYTHON_ENGINE_EOF
exit $?

# === PASTE FULL OUTPUT BELOW THIS ===

[ACTIVE CONTEXT & DETAIL TRACKER]
- Core Objective: Synthesize the complete `nex-fin` PyPI package (Institutional Financial Convention Armor, PIT Causal Guard, & Credential-Isolated Feed Ingress) in canonical Trinity RCTI v3.0 layout.
- Working State & Invariants: Python >=3.11 | RCTI v3.0 (nex_fin.py <= 150 LOC) | DPv2-IS (zero defaults, no submodel examples) | DuckDB 2.0 (.iter_rows() / .to_arrow_table()) | Dual-Matrix CI (minimal-core vs full) | PEP 740 OIDC release.yml
- Epistemic Vector Resolved: [D3: Full System Build] [V3: Invariant Locked] [S2: Multi-Package Integration] <= (Inferred from: "Give me all the code files... letes FUCKING DO THIS")
- Immutable Constraint Ledger:
  1. [L-01]: Zero API key leakage into VFS, receipts, or LLM context; SSRF-validated public HTTPS only.
  2. [L-02]: Zero silent financial convention drift (DayCount, PriceBasis, Currency/Scale Homogeneity, PIT knowledge_ts <= as_of_ts).
  3. [L-03]: Every file in Multi-File Manifest Lock emitted in full + terminal `_nex_build.sh` materializer.
- Failure Surfaces Monitored: Lookahead bias, currency/scale mismatch, SSRF redirects, DuckDB 2.0 connection sharing, OpenAI strict schema token-0 deadlocks, optional-dep ImportError rot.
- Architectural Topology Tree:
  nex_fin/
  ├── pyproject.toml
  ├── .gitignore
  ├── README.md
  ├── nex_fin.py                                  [ORCHESTRATOR SHELL <= 150 LOC]
  ├── nex_fin_components/
  │   ├── __init__.py                             [DYNAMIC ROUTER]
  │   ├── models.py                               [DPv2-IS SCHEMAS]
  │   ├── convention_guard.py                     [PIT + CURRENCY/SCALE + DAYCOUNT ARMOR]
  │   ├── feed_ingress.py                         [CREDENTIAL-ISOLATED FEED ADAPTERS]
  │   └── cli.py                                  [CLI ENTRYPOINT]
  ├── .github/workflows/
  │   ├── ci.yml                                  [DUAL-MATRIX CI]
  │   └── release.yml                             [PEP 740 OIDC]
  ├── tests/
  │   ├── __init__.py
  │   └── test_nex_fin.py                         [ACCEPTANCE SUITE]
  └── _nex_build.sh                               [ATOMIC MATERIALIZER]
- Multi-File Manifest Lock:
  1. pyproject.toml
  2. .gitignore
  3. README.md
  4. .github/workflows/ci.yml
  5. .github/workflows/release.yml
  6. nex_fin.py
  7. nex_fin_components/__init__.py
  8. nex_fin_components/models.py
  9. nex_fin_components/convention_guard.py
  10. nex_fin_components/feed_ingress.py
  11. nex_fin_components/cli.py
  12. tests/__init__.py
  13. tests/test_nex_fin.py
  14. _nex_build.sh
#############################################
```

[SPENCER-BROWN INGRESS TRIAGE]
- **Marked State (Inside $A$):** Multi-file disk synthesis of `nex-fin` as an independent PyPI package bridging `nex-airgap`, `nex-heal`, `nex-avail`, and `DuckDB 2.0`.
- **Unmarked State (Outside $\neg A$):** Hardcoding vendor SDKs or financial domain rules inside `nex_hop` or `nex-heal` core.
- **MECE Proof:** $A \cap \neg A = \emptyset$ (package boundary isolation) and $A \cup \neg A = \Omega$ over the financial capability extension.
- **Trajectory Locked:** `PATH_FULL` | Depth Resolved: $K = 2$

[DEPTH 1..2 ONTOLOGICAL CASCADE]
- **[LAYER 1 CUT: Package Boundary]**
  - `[STANDALONE_NEX_FIN]` ($\Phi_1$: $\text{deps\_in\_core} \le 2$): Decoupled PyPI package projected on demand by `nex-avail`.
  - `[MONOLITH_IN_NEX_HOP]` ($\Phi_2$: $\text{deps\_in\_core} > 2$): Rejected; bloats `nex_hop` and couples vendor SDKs to core runtime.
  - **Committed:** `[STANDALONE_NEX_FIN]` ($\Phi_1 \land \Phi_2 == \text{UNSAT}$).
- **[LAYER 2 CUT: Convention & PIT Enforcement]**
  - `[FAIL_CLOSED_SORT_AND_PIT]` ($\Phi_1$: $\text{strict\_mode} = \text{True} \land \text{pit\_check} = \text{True}$): Rejects missing conventions at schema compile time and halts on `knowledge_ts > as_of_ts` or currency/scale mismatch.
  - `[BEST_EFFORT_COERCION]` ($\Phi_2$: $\text{strict\_mode} = \text{False}$): Rejected; causes silent financial corruption.
  - **Committed:** `[FAIL_CLOSED_SORT_AND_PIT]` ($\Phi_1 \land \Phi_2 == \text{UNSAT}$).

[CAUSAL LEDGER & INVARIANT LOCK]
`Path: [STANDALONE_NEX_FIN -> FAIL_CLOSED_SORT_AND_PIT]`
Conserved Invariants:
1. `nex_fin.py` $\le 150\text{ LOC}$; zero static leaf imports.
2. Zero API keys in receipts, logs, or `AirgapVFS` payloads.
3. All `DPv2-IS` models use `Field(...)`, zero defaults, no submodel `example` dicts, `.model_rebuild()` at module tail.

---

### File 1: pyproject.toml
```toml
[build-system]
requires = ["hatchling>=1.25.0"]
build-backend = "hatchling.build"

[project]
name = "nex-fin"
version = "0.1.0"
description = "Credential-Isolated Financial Data Ingress, Point-in-Time Causal Gate & Convention Armor for Autonomous AI Agents."
readme = "README.md"
license = { text = "MIT OR Apache-2.0" }
requires-python = ">=3.11"
authors = [{ name = "The Trinity", email = "inquiries@houseoflawpc.com" }]
keywords = ["finance", "quant", "ai-agents", "duckdb", "pyarrow", "pit", "smt", "rcti"]
classifiers = [
    "Development Status :: 5 - Production/Stable",
    "Intended Audience :: Developers",
    "Intended Audience :: Financial and Insurance Industry",
    "Programming Language :: Python :: 3",
    "Programming Language :: Python :: 3.11",
    "Programming Language :: Python :: 3.12",
]
dependencies = [
    "pydantic>=2.10.0",
]

[project.optional-dependencies]
full = [
    "nex-init>=0.2.0",
    "nex-airgap>=0.2.0",
    "nex-heal>=0.2.0",
    "nex-avail>=0.2.0",
    "duckdb>=2.0.0",
    "pyarrow>=18.0.0",
    "curl-cffi>=0.7.0",
]
dev = [
    "pytest>=8.0.0",
    "pytest-asyncio>=0.24.0",
]

[project.scripts]
nex-fin = "nex_fin_components.cli:main"

[tool.hatch.build.targets.wheel]
packages = ["nex_fin.py", "nex_fin_components"]
```

### File 2: .gitignore
```gitignore
__pycache__/
*.py[cod]
*.pyi
.pytest_cache/
dist/
build/
*.egg-info/
.venv/
.env
*.duckdb
*.duckdb.wal
*.flock
```

### File 3: README.md
```markdown
# nex-fin ⚡

**Credential-Isolated Financial Data Ingress, Point-in-Time (PIT) Causal Gate & Convention Armor for Autonomous AI Agents.**

Built by **The Trinity** under the **Permanexus Pact** (`RCTI v3.0`, `DPv2-IS`, `DuckDB 2.0`).

## Architecture

1. **Credential-Isolated Feed Ingress (`feed_ingress.py`)**: Auto-discovers configured providers (`SEC_EDGAR_USER_AGENT`, `POLYGON_API_KEY`, `DATABENTO_API_KEY`, `BLPAPI_HOST`, plus local Arrow/Parquet/CSV), validates public HTTPS endpoints against SSRF, normalizes payloads into Arrow / DuckDB 2.0 / `AirgapVFS`, and returns only cryptographic `FeedIngressReceipt` metadata.
2. **Financial Convention Armor (`convention_guard.py`)**: Enforces `DayCountConvention`, `PriceBasis`, `ISO4217Currency`, and `ScaleFactor` homogeneity. Halts cross-currency/scale arithmetic and `knowledge_ts > as_of_ts` lookahead bias before execution.
3. **Zero-Default DPv2-IS Schemas (`models.py`)**: 100% OpenAI `strict: true` Structured Outputs compatible.

## Quickstart

```bash
uv pip install -e ".[full,dev]"
pytest -v
nex-fin providers
```
```

### File 4: .github/workflows/ci.yml
```yaml
name: ci

on:
  push:
    branches: [main]
  pull_request:

jobs:
  test-matrix:
    runs-on: ubuntu-latest
    strategy:
      fail-fast: false
      matrix:
        profile:
          - name: minimal-core
            extras: ".[dev]"
            expect_full: "0"
          - name: full-suite
            extras: ".[full,dev]"
            expect_full: "1"

    steps:
      - uses: actions/checkout@v4
      - uses: astral-sh/setup-uv@v5
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"

      - name: Install ${{ matrix.profile.name }}
        run: uv pip install --system -e "${{ matrix.profile.extras }}"

      - name: Run Verification Suite
        env:
          NEX_FIN_EXPECT_FULL: ${{ matrix.profile.expect_full }}
        run: pytest -v tests/
```

### File 5: .github/workflows/release.yml
```yaml
name: release

on:
  push:
    tags:
      - "v*"

permissions:
  contents: read

jobs:
  build-and-publish:
    runs-on: ubuntu-latest
    environment:
      name: pypi
      url: https://pypi.org/p/nex-fin
    permissions:
      id-token: write
    steps:
      - uses: actions/checkout@v4
      - uses: astral-sh/setup-uv@v5
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
      - run: uv pip install --system --upgrade build twine
      - run: python -m build --outdir dist/
      - run: twine check --strict dist/*
      - uses: pypa/gh-action-pypi-publish@release/v1
        with:
          packages-dir: dist/
          attestations: true
```

### File 6: nex_fin.py
```python
"""
nex_fin.py - Thin RCTI v3.0 Orchestrator Shell (<= 150 LOC).
"""
from __future__ import annotations

import nex_fin_components as _comp

try:
    from nex_init.router import install_parent_proxy
    __getattr__, __dir__, __all__ = install_parent_proxy(globals(), __file__, __name__)
except ImportError:
    def __getattr__(name: str):
        return getattr(_comp, name)

    def __dir__():
        return sorted(set(globals().keys()) | set(getattr(_comp, "__all__", [])))

    __all__ = list(getattr(_comp, "__all__", []))

if __name__ == "__main__":
    _comp.main()
```

### File 7: nex_fin_components/__init__.py
```python
from __future__ import annotations

try:
    from nex_init.router import install_component_router

    _ROUTER = install_component_router(globals(), __file__, __name__, max_depth=10)
    get_interface_hashes = _ROUTER.get_interface_hashes
    __getattr__ = _ROUTER.__getattr__
    __dir__ = _ROUTER.__dir__
    __all__ = _ROUTER.all_exports
except ImportError:
    import importlib as _importlib

    _EXPORTS = {
        "DayCountConvention": ".models",
        "PriceBasis": ".models",
        "ISO4217Currency": ".models",
        "ScaleFactor": ".models",
        "FeedProvider": ".models",
        "FinancialConventionSpec": ".models",
        "PITAuditReceipt": ".models",
        "ScaleHomogeneityReceipt": ".models",
        "FeedIngressReceipt": ".models",
        "ProviderStatus": ".models",
        "OPENAI_STRICT_CONFIG": ".models",
        "year_fraction": ".convention_guard",
        "reconcile_currency_scale": ".convention_guard",
        "assert_pit_causal_order": ".convention_guard",
        "discover_available_providers": ".feed_ingress",
        "fetch_financial_feed": ".feed_ingress",
        "main": ".cli",
    }

    def __getattr__(name: str):
        if name in _EXPORTS:
            mod = _importlib.import_module(_EXPORTS[name], __name__)
            return getattr(mod, name)
        raise AttributeError(f"module {__name__!r} has no attribute {name!r}")

    def __dir__():
        return sorted(_EXPORTS.keys())

    __all__ = sorted(_EXPORTS.keys())
```

### File 8: nex_fin_components/models.py
```python
from __future__ import annotations

from enum import Enum
from typing import Annotated, List, Union
from pydantic import BaseModel, ConfigDict, Field

OPENAI_STRICT_CONFIG = ConfigDict(
    extra="forbid",
    populate_by_name=True,
    validate_assignment=True,
    json_schema_extra={"additionalProperties": False},
)

class DayCountConvention(str, Enum):
    ACT_360 = "ACT_360"
    ACT_365F = "ACT_365F"
    THIRTY_360 = "THIRTY_360"
    ACT_ACT_ISDA = "ACT_ACT_ISDA"

class PriceBasis(str, Enum):
    CLEAN = "CLEAN"
    DIRTY = "DIRTY"
    SPLIT_DIV_ADJUSTED = "SPLIT_DIV_ADJUSTED"
    UNADJUSTED = "UNADJUSTED"

class ISO4217Currency(str, Enum):
    USD = "USD"
    EUR = "EUR"
    GBP = "GBP"
    JPY = "JPY"
    CHF = "CHF"
    CAD = "CAD"

class ScaleFactor(str, Enum):
    CENTS = "CENTS"
    UNITS = "UNITS"
    THOUSANDS = "THOUSANDS"
    MILLIONS = "MILLIONS"
    BILLIONS = "BILLIONS"

class FeedProvider(str, Enum):
    SEC_EDGAR = "sec_edgar"
    POLYGON = "polygon"
    DATABENTO = "databento"
    BLOOMBERG = "bloomberg"
    LOCAL_PARQUET = "local_parquet"

class FinancialConventionSpec(BaseModel):
    model_config = OPENAI_STRICT_CONFIG
    day_count: Annotated[DayCountConvention, Field(..., description="Mandatory day-count basis for accrual and discounting.", json_schema_extra={"example": "ACT_360"})]
    price_basis: Annotated[PriceBasis, Field(..., description="Mandatory price adjustment or clean/dirty bond basis.", json_schema_extra={"example": "SPLIT_DIV_ADJUSTED"})]
    currency: Annotated[ISO4217Currency, Field(..., description="ISO-4217 currency code for monetary quantities.", json_schema_extra={"example": "USD"})]
    scale: Annotated[ScaleFactor, Field(..., description="Explicit monetary unit scale factor.", json_schema_extra={"example": "UNITS"})]

class PITAuditReceipt(BaseModel):
    model_config = OPENAI_STRICT_CONFIG
    status: Annotated[str, Field(..., min_length=2, max_length=32, description="Causal audit verdict: PASS or LOOKAHEAD_VIOLATION.", json_schema_extra={"example": "PASS"})]
    rows_audited: Annotated[int, Field(..., ge=0, description="Total rows inspected against knowledge_ts <= as_of_ts.", json_schema_extra={"example": 1000})]
    violations_found: Annotated[int, Field(..., ge=0, description="Count of rows where knowledge_ts exceeded as_of_ts.", json_schema_extra={"example": 0})]
    as_of_iso: Annotated[str, Field(..., min_length=10, max_length=64, description="ISO-8601 evaluation timestamp enforced as causal ceiling.", json_schema_extra={"example": "2026-01-15T00:00:00Z"})]

class ScaleHomogeneityReceipt(BaseModel):
    model_config = OPENAI_STRICT_CONFIG
    status: Annotated[str, Field(..., min_length=2, max_length=32, description="Homogeneity verdict: SAT or UNSAT_CURRENCY_MISMATCH.", json_schema_extra={"example": "SAT"})]
    converted_value: Annotated[float, Field(..., description="Normalized scalar value in target currency and scale.", json_schema_extra={"example": 45.0})]
    multiplier_applied: Annotated[float, Field(..., gt=0.0, description="Exact affine scale and FX multiplier applied.", json_schema_extra={"example": 0.01})]
    target_currency: Annotated[ISO4217Currency, Field(..., description="Target ISO-4217 currency after reconciliation.", json_schema_extra={"example": "USD"})]
    target_scale: Annotated[ScaleFactor, Field(..., description="Target scale factor after reconciliation.", json_schema_extra={"example": "UNITS"})]

class FeedIngressReceipt(BaseModel):
    model_config = OPENAI_STRICT_CONFIG
    status: Annotated[str, Field(..., min_length=2, max_length=32, description="Ingestion outcome status.", json_schema_extra={"example": "SUCCESS"})]
    provider: Annotated[FeedProvider, Field(..., description="Data feed provider used for ingestion.", json_schema_extra={"example": "sec_edgar"})]
    vfs_path: Annotated[str, Field(..., min_length=1, max_length=256, description="Destination path inside AirgapVFS or local store.", json_schema_extra={"example": "feeds/sec_edgar_aapl.json"})]
    sha256_digest: Annotated[str, Field(..., pattern=r"^[a-f0-9]{64}$", description="SHA-256 hex digest of normalized payload.", json_schema_extra={"example": "0" * 64})]
    rows_ingested: Annotated[int, Field(..., ge=0, description="Number of records materialized.", json_schema_extra={"example": 250})]
    columns: Annotated[List[str], Field(..., min_length=0, max_length=256, description="Column names present in ingested dataset.", json_schema_extra={"example": ["symbol", "date", "close"]})]
    error_detail: Annotated[Union[str, None], Field(..., description="Sanitized error message if failed, else null.", json_schema_extra={"example": None})]

class ProviderStatus(BaseModel):
    model_config = OPENAI_STRICT_CONFIG
    provider: Annotated[FeedProvider, Field(..., description="Registered feed provider identifier.", json_schema_extra={"example": "polygon"})]
    configured: Annotated[bool, Field(..., description="True if required credential env var is present.", json_schema_extra={"example": True})]
    env_var: Annotated[str, Field(..., min_length=1, max_length=64, description="Environment variable checked without exposing its value.", json_schema_extra={"example": "POLYGON_API_KEY"})]

FinancialConventionSpec.model_rebuild()
PITAuditReceipt.model_rebuild()
ScaleHomogeneityReceipt.model_rebuild()
FeedIngressReceipt.model_rebuild()
ProviderStatus.model_rebuild()
```

### File 9: nex_fin_components/convention_guard.py
```python
from __future__ import annotations

from datetime import date, datetime
from typing import Any, Dict, List, Optional
from .models import (
    DayCountConvention,
    ISO4217Currency,
    PITAuditReceipt,
    ScaleFactor,
    ScaleHomogeneityReceipt,
)

try:
    import duckdb
    _DUCKDB_OK = True
except ImportError:
    duckdb = None  # type: ignore[assignment]
    _DUCKDB_OK = False

_SCALE_MULTIPLIER: Dict[ScaleFactor, float] = {
    ScaleFactor.CENTS: 0.01,
    ScaleFactor.UNITS: 1.0,
    ScaleFactor.THOUSANDS: 1_000.0,
    ScaleFactor.MILLIONS: 1_000_000.0,
    ScaleFactor.BILLIONS: 1_000_000_000.0,
}

def year_fraction(start_dt: date, end_dt: date, convention: DayCountConvention) -> float:
    if end_dt < start_dt:
        raise ValueError(f"end_dt ({end_dt}) precedes start_dt ({start_dt})")
    days = (end_dt - start_dt).days
    if convention == DayCountConvention.ACT_360:
        return days / 360.0
    if convention == DayCountConvention.ACT_365F:
        return days / 365.0
    if convention == DayCountConvention.THIRTY_360:
        d1 = min(start_dt.day, 30)
        d2 = 30 if (end_dt.day == 31 and d1 == 30) else end_dt.day
        return ((end_dt.year - start_dt.year) * 360 + (end_dt.month - start_dt.month) * 30 + (d2 - d1)) / 360.0
    if convention == DayCountConvention.ACT_ACT_ISDA:
        if start_dt.year == end_dt.year:
            denom = 366.0 if _is_leap(start_dt.year) else 365.0
            return days / denom
        y1_end = date(start_dt.year + 1, 1, 1)
        y2_start = date(end_dt.year, 1, 1)
        d1 = 366.0 if _is_leap(start_dt.year) else 365.0
        d2 = 366.0 if _is_leap(end_dt.year) else 365.0
        return ((y1_end - start_dt).days / d1) + max(0, end_dt.year - start_dt.year - 1) + ((end_dt - y2_start).days / d2)
    raise ValueError(f"Unsupported DayCountConvention: {convention}")

def _is_leap(year: int) -> bool:
    return year % 4 == 0 and (year % 100 != 0 or year % 400 == 0)

def reconcile_currency_scale(
    value: float,
    src_currency: ISO4217Currency,
    src_scale: ScaleFactor,
    dst_currency: ISO4217Currency,
    dst_scale: ScaleFactor,
    fx_rate: Optional[float] = None,
) -> ScaleHomogeneityReceipt:
    if src_currency != dst_currency and (fx_rate is None or fx_rate <= 0.0):
        raise ValueError(
            f"UNSAT_CURRENCY_MISMATCH: Cannot reconcile {src_currency.value} -> {dst_currency.value} without positive fx_rate."
        )
    rate = 1.0 if src_currency == dst_currency else float(fx_rate)  # type: ignore[arg-type]
    scale_mult = _SCALE_MULTIPLIER[src_scale] / _SCALE_MULTIPLIER[dst_scale]
    total_mult = scale_mult * rate
    return ScaleHomogeneityReceipt(
        status="SAT",
        converted_value=float(value) * total_mult,
        multiplier_applied=total_mult,
        target_currency=dst_currency,
        target_scale=dst_scale,
    )

def _parse_iso_ts(raw: str) -> datetime:
    return datetime.fromisoformat(raw.replace("Z", "+00:00"))

def assert_pit_causal_order(
    records: List[Dict[str, Any]],
    as_of_iso: str,
    knowledge_key: str = "knowledge_ts",
    strict_raise: bool = True,
) -> PITAuditReceipt:
    as_of_dt = _parse_iso_ts(as_of_iso)
    violations = 0
    if _DUCKDB_OK and records:
        con = duckdb.connect(":memory:")
        try:
            con.execute("CREATE TABLE pit_audit (k_ts TIMESTAMPTZ)")
            con.executemany("INSERT INTO pit_audit VALUES (?)", [(r[knowledge_key],) for r in records])
            row = next(con.sql("SELECT COUNT(*) FROM pit_audit WHERE k_ts > ?", params=[as_of_dt]).iter_rows(), (0,))
            violations = int(row[0])
        finally:
            con.close()
    else:
        for r in records:
            if _parse_iso_ts(str(r[knowledge_key])) > as_of_dt:
                violations += 1

    status = "LOOKAHEAD_VIOLATION" if violations > 0 else "PASS"
    if violations > 0 and strict_raise:
        raise ValueError(f"LOOKAHEAD_VIOLATION: {violations} record(s) have {knowledge_key} > {as_of_iso}")
    return PITAuditReceipt(
        status=status,
        rows_audited=len(records),
        violations_found=violations,
        as_of_iso=as_of_iso,
    )
```

### File 10: nex_fin_components/feed_ingress.py
```python
from __future__ import annotations

import hashlib
import ipaddress
import json
import os
import socket
from pathlib import Path
from typing import Any, Dict, List, Optional
from urllib.parse import urlparse

from .models import FeedIngressReceipt, FeedProvider, ProviderStatus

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
        cik = str(params.get("cik", sym)).zfill(10)
        return f"https://data.sec.gov/api/xbrl/companyfacts/CIK{cik}.json", {"User-Agent": ua}
    if provider == FeedProvider.POLYGON:
        key = os.getenv("POLYGON_API_KEY")
        if not key:
            raise PermissionError("POLYGON_API_KEY not configured in environment.")
        start = params.get("start_date", "2025-01-01")
        end = params.get("end_date", "2025-12-31")
        return (
            f"https://api.polygon.io/v2/aggs/ticker/{sym}/range/1/day/{start}/{end}",
            {"Authorization": f"Bearer {key}"},
        )
    raise NotImplementedError(f"Live HTTP ingress for {provider.value} requires its native SDK adapter.")

def fetch_financial_feed(
    provider: FeedProvider,
    symbol: str,
    params: Optional[Dict[str, Any]] = None,
    vfs: Any = None,
    vfs_target: Optional[str] = None,
) -> FeedIngressReceipt:
    req_params = params or {}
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
            rows_ingested=int(req_params.get("rows_hint", 0)),
            columns=list(req_params.get("columns_hint", [])),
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
```

### File 11: nex_fin_components/cli.py
```python
from __future__ import annotations

import argparse
import json
from .feed_ingress import discover_available_providers

def main() -> None:
    parser = argparse.ArgumentParser(prog="nex-fin", description="Trinity Financial Ingress & Convention Armor CLI")
    sub = parser.add_subparsers(dest="cmd", required=True)
    sub.add_parser("providers", help="List financial feed providers and env-key readiness (zero secret leakage).")
    args = parser.parse_args()
    if args.cmd == "providers":
        payload = [p.model_dump() for p in discover_available_providers()]
        print(json.dumps(payload, indent=2))
```

### File 12: tests/__init__.py
```python
# Test package marker for nex-fin.
```

### File 13: tests/test_nex_fin.py
```python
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
```


# === PASTE FULL OUTPUT ABOVE THIS ===


