CREATE OR REPLACE TABLE stg_fintrust.stg_payments AS
SELECT
  p.payment_id,
  p.loan_id,
  p.installment_id,
  p.payment_date,
  p.payment_amount,
  p.payment_channel,
  COALESCE(UPPER(TRIM(p.payment_channel)), 'UNKNOWN') AS payment_channel_norm,
  p.payment_status,
  p.loaded_at,
  i.installment_id IS NOT NULL
    AND i.loan_id = p.loan_id AS qc_installment_matches_loan,
  i.installment_id IS NULL AS qc_unknown_installment,
  p.payment_status = 'CONFIRMED'
    AND p.payment_amount > 0
    AND i.installment_id IS NOT NULL
    AND i.loan_id = p.loan_id AS is_valid_for_metrics,
  i.due_date AS installment_due_date,
  i.installment_status AS installment_status_at_source,
  p.payment_date > i.due_date AS installment_was_overdue_at_payment
FROM raw_fintrust.payments p
LEFT JOIN stg_fintrust.stg_installments i
  ON p.installment_id = i.installment_id
 AND p.loan_id = i.loan_id;
