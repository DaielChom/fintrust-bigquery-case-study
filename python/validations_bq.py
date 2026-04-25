"""BigQuery-backed validation runners."""

from __future__ import annotations

from typing import Sequence

from google.cloud import bigquery

from validations import ValidationFinding, compare_expected_counts


def fetch_raw_table_counts(client: bigquery.Client) -> dict[str, int]:
    sql = """
    SELECT 'raw_fintrust.customers' AS t, COUNT(*) AS c FROM raw_fintrust.customers
    UNION ALL SELECT 'raw_fintrust.loans', COUNT(*) FROM raw_fintrust.loans
    UNION ALL SELECT 'raw_fintrust.installments', COUNT(*) FROM raw_fintrust.installments
    UNION ALL SELECT 'raw_fintrust.payments', COUNT(*) FROM raw_fintrust.payments
    """
    rows = list(client.query(sql).result())
    return {row["t"]: int(row["c"]) for row in rows}


def fetch_staging_payment_quality(client: bigquery.Client) -> ValidationFinding:
    sql = """
    SELECT
      COUNTIF(NOT is_valid_for_metrics) AS excluded,
      COUNTIF(qc_unknown_installment) AS unknown_installment,
      COUNT(*) AS total
    FROM stg_fintrust.stg_payments
    """
    row = list(client.query(sql).result())[0]
    msg = (
        f"stg_payments: total={row['total']}, excluded_from_metrics={row['excluded']}, "
        f"unknown_installment_flag={row['unknown_installment']}"
    )
    return ValidationFinding(code="STG_PAYMENTS_QUALITY", message=msg, ok=True)


def run_all_validations(client: bigquery.Client) -> Sequence[ValidationFinding]:
    counts = fetch_raw_table_counts(client)
    out: list[ValidationFinding] = list(compare_expected_counts(counts))
    out.append(fetch_staging_payment_quality(client))
    return out
