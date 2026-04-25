-- Confirmed, reconciled payments with dimensions for recaudo and BI.
CREATE OR REPLACE TABLE dm_fintrust.dm_fct_payment_applied AS
SELECT
  p.payment_id,
  p.payment_date,
  p.payment_amount,
  IFNULL(p.installment_was_overdue_at_payment, FALSE) AS installment_was_overdue_at_payment,
  p.loan_id,
  l.customer_id,
  c.city,
  c.segment,
  l.cohort_month,
  l.origination_date,
  l.product_type,
  l.loan_status,
  p.payment_channel_norm
FROM stg_fintrust.stg_payments p
INNER JOIN stg_fintrust.stg_loans l ON p.loan_id = l.loan_id
INNER JOIN stg_fintrust.stg_customers c ON l.customer_id = c.customer_id
WHERE p.is_valid_for_metrics;
