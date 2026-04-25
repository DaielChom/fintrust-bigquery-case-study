-- Loan-level balances and delinquency as of fixed analytical date (see docs).
CREATE OR REPLACE TABLE dm_fintrust.dm_loan_portfolio_snapshot AS
WITH params AS (
  SELECT DATE '2025-04-30' AS as_of_date
),
clean_installments AS (
  SELECT
    i.*,
    (SELECT as_of_date FROM params) AS as_of_date
  FROM stg_fintrust.stg_installments i
  WHERE NOT IFNULL(i.qc_orphan_loan, FALSE)
    AND NOT IFNULL(i.qc_installment_out_of_term, FALSE)
),
agg AS (
  SELECT
    i.loan_id,
    SUM(
      IF(
        i.installment_status = 'PAID',
        0,
        IF(i.due_date < i.as_of_date, i.scheduled_total, 0)
      )
    ) AS balance_mora_amt,
    SUM(
      IF(
        i.installment_status = 'PAID',
        0,
        IF(i.due_date >= i.as_of_date, i.scheduled_total, 0)
      )
    ) AS balance_current_amt,
    MAX(
      IF(
        i.installment_status != 'PAID' AND i.due_date < i.as_of_date,
        DATE_DIFF(i.as_of_date, i.due_date, DAY),
        0
      )
    ) AS max_days_past_due
  FROM clean_installments i
  GROUP BY i.loan_id
)
SELECT
  l.loan_id,
  l.customer_id,
  l.cohort_month,
  l.origination_date,
  l.principal_amount,
  l.loan_status,
  l.product_type,
  IFNULL(a.balance_mora_amt, 0) AS balance_mora_amt,
  IFNULL(a.balance_current_amt, 0) AS balance_current_amt,
  IFNULL(a.max_days_past_due, 0) AS max_days_past_due,
  IFNULL(a.balance_mora_amt, 0) + IFNULL(a.balance_current_amt, 0) AS balance_total_scheduled_open,
  (SELECT as_of_date FROM params) AS as_of_date
FROM stg_fintrust.stg_loans l
LEFT JOIN agg a ON l.loan_id = a.loan_id
WHERE NOT l.qc_orphan_customer;
