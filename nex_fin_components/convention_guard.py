from __future__ import annotations

from datetime import date, datetime
from typing import Any, Dict, List, Optional, Union
from .models import (
    DayCountConvention,
    ISO4217Currency,
    PITAuditReceipt,
    PITRecord,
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

def _extract_field(rec: Union[PITRecord, Dict[str, Any]], key: str) -> Any:
    return rec[key] if isinstance(rec, dict) else getattr(rec, key)

def assert_pit_causal_order(
    records: List[PITRecord],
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
            con.executemany(
                "INSERT INTO pit_audit VALUES (?)",
                [(_extract_field(r, knowledge_key),) for r in records],
            )
            row = next(con.sql("SELECT COUNT(*) FROM pit_audit WHERE k_ts > ?", params=[as_of_dt]).iter_rows(), (0,))
            violations = int(row[0])
        finally:
            con.close()
    else:
        for r in records:
            if _parse_iso_ts(str(_extract_field(r, knowledge_key))) > as_of_dt:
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