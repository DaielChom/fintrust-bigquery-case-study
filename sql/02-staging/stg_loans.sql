CREATE OR REPLACE TABLE stg_fintrust.stg_loans AS
SELECT
  l.loan_id,
  l.customer_id,
  l.origination_date,
  DATE_TRUNC(l.origination_date, MONTH) AS cohort_month,
  l.principal_amount,
  l.annual_rate,
  l.term_months,
  l.loan_status,
  l.product_type,
  c.customer_id IS NULL AS qc_orphan_customer
FROM raw_fintrust.loans l
LEFT JOIN stg_fintrust.stg_customers c ON l.customer_id = c.customer_id;
