-- Wide loan-level dataset for Power BI / Tableau / Looker (grain: loan_id).
CREATE OR REPLACE VIEW dm_fintrust.vw_bi_portfolio_daily AS
SELECT
  s.loan_id,
  s.customer_id,
  c.city,
  c.segment,
  s.cohort_month,
  s.origination_date,
  s.principal_amount,
  s.loan_status,
  s.product_type,
  s.balance_mora_amt,
  s.balance_current_amt,
  s.max_days_past_due,
  s.balance_total_scheduled_open,
  s.as_of_date,
  IFNULL(p.total_paid_valid, 0) AS total_collections_valid,
  IFNULL(p.last_payment_date, CAST(NULL AS DATE)) AS last_payment_date
FROM dm_fintrust.dm_loan_portfolio_snapshot s
INNER JOIN stg_fintrust.stg_customers c ON s.customer_id = c.customer_id
LEFT JOIN (
  SELECT
    loan_id,
    SUM(payment_amount) AS total_paid_valid,
    MAX(payment_date) AS last_payment_date
  FROM dm_fintrust.dm_fct_payment_applied
  GROUP BY loan_id
) p ON s.loan_id = p.loan_id;
