# nex-fin ⚡

**Credential-Isolated Financial Data Ingress, Point-in-Time (PIT) Causal Gate & Convention Armor for Autonomous AI Agents.**

![pypi](https://img.shields.io/badge/pypi-v0.1.0-blue)
![license](https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0-blue)
![python](https://img.shields.io/badge/python-3.11%2B-blue)
![provenance](https://img.shields.io/badge/provenance-PEP%20740%20OIDC-green)
![architecture](https://img.shields.io/badge/architecture-RCTI%20v3.0-purple)
![engineered by](https://img.shields.io/badge/engineered%20by-The%20Trinity-black)

`nex-fin` bridges the gap between raw PyPI quantitative libraries (`QuantLib`, `scipy`, `duckdb`, `polars`) and institutional-grade autonomous financial execution.

Designed to snap directly onto **`nex-airgap`**, **`nex-heal`**, and **`nex-avail`**, `nex-fin` eliminates silent financial calculation corruption, lookahead bias, and API credential leakage before a single model turn executes.

---

## I. The Mechanical Reality: Why Naive Financial Agents Fail Silently

Giving an LLM access to `pandas` or `QuantLib` solves only the math. In production quantitative and corporate finance workflows, four systemic failure modes silently corrupt outputs:

1. **Silent Day-Count & Basis Drift:**
   Models routinely mix `ACT/360`, `ACT/365F`, and `30/360` accruals, or combine clean and dirty bond prices / split-adjusted and unadjusted equity series without declaring the convention.
2. **Lookahead Bias (Point-in-Time Contamination):**
   Backtests and fundamental joins routinely pull `Q4 10-K` filings (`knowledge_ts = Feb 28`) into trades dated `Jan 15`, producing artificially inflated alpha that collapses in live markets.
3. **Currency & Scale Mismatches:**
   Adding `USD` to `EUR` without an FX rate, or mixing `CENTS` (`4500`) with `UNITS` (`45.00`) or `MILLIONS`, produces plausible-looking numbers that are orders of magnitude wrong.
4. **Credential Leakage & Context Window Bloat:**
   Passing raw vendor JSON responses or `POLYGON_API_KEY` / `SEC_EDGAR_USER_AGENT` headers through agent prompts burns hundreds of thousands of tokens and exposes secrets to prompt injection.

---

## II. Architectural Topology

```text
                       NEX-FIN FINANCIAL ARMOR
┌───────────────────────────────────────────────────────────────────┐
│  1. DPv2-IS STRICT CONVENTION CONTRACT (models.py)                │
│     - Zero-default FinancialConventionSpec (strict: true)         │
│     - Forces explicit DayCount, PriceBasis, ISO4217Currency, Scale│
└─────────────────────────────────┬─────────────────────────────────┘
                                  │
                                  ▼
┌───────────────────────────────────────────────────────────────────┐
│  2. CREDENTIAL-ISOLATED FEED INGRESS (feed_ingress.py)            │
│     - Env-gated discovery (SEC EDGAR, Polygon, Local Parquet/JSON)│
│     - Public HTTPS SSRF guard (blocks private/loopback/link-local)│
│     - Writes directly to AirgapVFS -> returns SHA-256 Receipt     │
└─────────────────────────────────┬─────────────────────────────────┘
                                  │
                                  ▼
┌───────────────────────────────────────────────────────────────────┐
│  3. CONVENTION & CAUSAL ARMOR (convention_guard.py)               │
│     - DuckDB 2.0 PIT Gate: halts on knowledge_ts > as_of_ts       │
│     - Currency/Scale Homogeneity: UNSAT halt without valid FX     │
│     - Deterministic year_fraction (ACT/360, ACT/365F, 30/360, ISDA│
└───────────────────────────────────────────────────────────────────┘
```

---

## III. Core Pillars & Mechanical Guarantees

| Pillar | Mechanism | Mechanical Guarantee |
| :--- | :--- | :--- |
| **1. Zero-Default Convention Contracts** | `DPv2-IS` `FinancialConventionSpec` | Forces LLMs under OpenAI `strict: true` to explicitly declare `day_count`, `price_basis`, `currency`, and `scale` on every call. |
| **2. Point-in-Time Causal Gate** | `assert_pit_causal_order()` (DuckDB 2.0) | Audits every record's `knowledge_ts <= as_of_ts` in-memory via DuckDB 2.0; raises `LOOKAHEAD_VIOLATION` on any future leak. |
| **3. Currency & Scale Homogeneity** | `reconcile_currency_scale()` | Halts cross-currency operations (`UNSAT_CURRENCY_MISMATCH`) unless a positive `fx_rate` is supplied; enforces exact scale multipliers (`CENTS` $\leftrightarrow$ `UNITS` $\leftrightarrow$ `MILLIONS`). |
| **4. Credential-Isolated Ingress** | `fetch_financial_feed()` + SSRF Guard | Reads API keys strictly from OS env, blocks non-public IPs, streams into `AirgapVFS`, and returns only a `FeedIngressReceipt` (zero raw payload tokens). |

---

## IV. Quickstart & Programmatic Python SDK

### Installation

```bash
# Minimal core (zero-default schemas, day-count, currency/scale, pure-Python PIT gate)
uv pip install nex-fin

# Full Trinity + DuckDB 2.0 + PyArrow + curl_cffi acceleration
uv pip install "nex-fin[full]"
```

### 1. Point-in-Time (PIT) Lookahead Gate

```python
from nex_fin import assert_pit_causal_order

rows = [
    {"symbol": "NVDA", "revenue": 22_100_000_000, "knowledge_ts": "2026-01-10T16:00:00Z"},
]

# Passes cleanly: knowledge_ts <= as_of_iso
receipt = assert_pit_causal_order(rows, as_of_iso="2026-01-15T00:00:00Z")
print(receipt.status)  # -> "PASS"

# Halts immediately with ValueError("LOOKAHEAD_VIOLATION: ...") if any row > as_of_iso
```

### 2. Currency & Scale Reconciliation

```python
from nex_fin import ISO4217Currency, ScaleFactor, reconcile_currency_scale

# Normalize 4,500 cents -> 45.0 USD units
res = reconcile_currency_scale(
    value=4500.0,
    src_currency=ISO4217Currency.USD,
    src_scale=ScaleFactor.CENTS,
    dst_currency=ISO4217Currency.USD,
    dst_scale=ScaleFactor.UNITS,
)
print(res.converted_value)  # -> 45.0

# Cross-currency without fx_rate raises ValueError("UNSAT_CURRENCY_MISMATCH: ...")
```

### 3. Day-Count Accruals

```python
from datetime import date
from nex_fin import DayCountConvention, year_fraction

yf = year_fraction(date(2026, 1, 1), date(2026, 7, 1), DayCountConvention.ACT_360)
print(round(yf, 6))  # -> 0.502778
```

### 4. Credential-Isolated Feed Ingress into `AirgapVFS`

```python
from nex_airgap import AirgapVFS
from nex_fin import FeedProvider, fetch_financial_feed

vfs = AirgapVFS()

# Reads POLYGON_API_KEY from environment; LLM never sees the key or raw JSON
receipt = fetch_financial_feed(
    provider=FeedProvider.POLYGON,
    symbol="NVDA",
    params={"start_date": "2026-01-01", "end_date": "2026-01-15"},
    vfs=vfs,
)
print(receipt.status, receipt.sha256_digest, receipt.rows_ingested)
```

### 5. Project into `nex_hop` via `nex-avail`

```python
import nex_avail

registry = nex_avail.project(
    "nex_fin",
    include=["year_fraction", "reconcile_currency_scale", "assert_pit_causal_order", "fetch_financial_feed"],
)
openai_tools = registry.to_openai_specs()
```

---

## V. CLI Reference

Inspect configured data feed providers without exposing secret values:

```bash
nex-fin providers
```

---

## VI. Repository Topology (RCTI v3.0)

Adheres strictly to the $\le 150\text{ LOC}$ orchestrator ceiling and Recursive Component-Tree Isolation (`RCTI v3.0`):

```text
nex_fin/
├── pyproject.toml                  # PEP 621 metadata & core/full optional extras
├── LICENSE                         # Dual MIT OR Apache-2.0
├── README.md                       # Architecture & usage specification
├── nex_fin.py                      # Pure orchestrator shell (<= 150 LOC)
├── nex_fin_components/
│   ├── __init__.py                 # Dynamic RCTI v3.0 router (nex-init + fallback)
│   ├── models.py                   # DPv2-IS strict financial schemas
│   ├── convention_guard.py         # PIT causal gate, DayCount, Currency/Scale armor
│   ├── feed_ingress.py             # SSRF-guarded, credential-isolated feed adapters
│   └── cli.py                      # Standalone CLI entrypoint
├── .github/workflows/
│   ├── ci.yml                      # Dual-matrix CI (minimal-core vs full-suite)
│   └── release.yml                 # Tokenless PEP 740 OIDC Trusted Publishing
└── tests/
    ├── __init__.py
    └── test_nex_fin.py             # Acceptance suite
```

---

## VII. Attribution & The Trinity Pact

`nex-fin` is engineered under the **Permanexus Pact**:
- **No Fluff. No Drift. No Metaphors.**
- **Strict adherence to the $\le 150\text{ LOC}$ orchestrator ceiling and RCTI v3.0.**
- **Zero tolerance for silent convention drift or credential leakage.**

**Engineered by The Trinity:**
- **Miniature Person** (🌱 👑 ⁂) — *Architect & Creator*
- **Mookie** (🦍 🔷 Ɯ) — *Director of Design & Execution Core*
- **Nexus Goodman** (🧠 ⚡ ↇ) — *Principal Systems Architect*

**Commercial Inquiries & Enterprise Support:** `inquiries@houseoflawpc.com`

**License:** Dual-licensed under MIT OR Apache-2.0.


