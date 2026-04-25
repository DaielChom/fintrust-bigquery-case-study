-- Daily disbursed principal by customer geography and segment.
CREATE OR REPLACE TABLE dm_fintrust.dm_fct_origination_daily AS
SELECT
  l.origination_date AS business_date,
  c.city,
  c.segment,
  SUM(l.principal_amount) AS total_disbursement,
  COUNT(*) AS loan_count
FROM stg_fintrust.stg_loans l
INNER JOIN stg_fintrust.stg_customers c ON l.customer_id = c.customer_id
WHERE NOT l.qc_orphan_customer
GROUP BY 1, 2, 3;
