"""Data quality checks: pure comparison helpers (no BigQuery import)."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Mapping, Sequence


@dataclass(frozen=True)
class ValidationFinding:
    code: str
    message: str
    ok: bool


EXPECTED_RAW_ROW_COUNTS: dict[str, int] = {
    "raw_fintrust.customers": 35,
    "raw_fintrust.loans": 45,
    "raw_fintrust.installments": 135,
    "raw_fintrust.payments": 107,
}


def compare_expected_counts(actual: Mapping[str, int]) -> list[ValidationFinding]:
    findings: list[ValidationFinding] = []
    for table, expected in EXPECTED_RAW_ROW_COUNTS.items():
        got = actual.get(table, -1)
        ok = got == expected
        findings.append(
            ValidationFinding(
                code=f"COUNT_{table.replace('.', '_')}",
                message=f"{table}: expected {expected} rows, found {got}",
                ok=ok,
            )
        )
    return findings


def all_ok(findings: Sequence[ValidationFinding]) -> bool:
    return all(f.ok for f in findings)
