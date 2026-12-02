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

class PITRecord(BaseModel):
    model_config = OPENAI_STRICT_CONFIG
    symbol: Annotated[str, Field(..., min_length=1, max_length=32, description="Ticker or entity identifier.", json_schema_extra={"example": "NVDA"})]
    knowledge_ts: Annotated[str, Field(..., min_length=10, max_length=64, description="ISO-8601 timestamp when the record became publicly known.", json_schema_extra={"example": "2026-01-10T16:00:00Z"})]
    value: Annotated[Union[float, None], Field(..., description="Optional numeric metric associated with the record.", json_schema_extra={"example": 22.1})]

class FeedQueryParams(BaseModel):
    model_config = OPENAI_STRICT_CONFIG
    cik: Annotated[Union[str, None], Field(..., description="10-digit SEC CIK identifier when querying sec_edgar.", json_schema_extra={"example": "0000320193"})]
    start_date: Annotated[Union[str, None], Field(..., description="ISO start date YYYY-MM-DD for range queries.", json_schema_extra={"example": "2026-01-01"})]
    end_date: Annotated[Union[str, None], Field(..., description="ISO end date YYYY-MM-DD for range queries.", json_schema_extra={"example": "2026-01-15"})]
    path: Annotated[Union[str, None], Field(..., description="Local file path when provider is local_parquet.", json_schema_extra={"example": None})]
    rows_hint: Annotated[Union[int, None], Field(..., description="Optional row count hint for local file ingress.", json_schema_extra={"example": None})]
    columns_hint: Annotated[List[str], Field(..., min_length=0, max_length=256, description="Column names hint for local file ingress.", json_schema_extra={"example": ["symbol", "close"]})]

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

PITRecord.model_rebuild()
FeedQueryParams.model_rebuild()
FinancialConventionSpec.model_rebuild()
PITAuditReceipt.model_rebuild()
ScaleHomogeneityReceipt.model_rebuild()
FeedIngressReceipt.model_rebuild()
ProviderStatus.model_rebuild()