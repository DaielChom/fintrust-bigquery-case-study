-- Example incremental load for payments using raw_fintrust.payments.loaded_at.
-- Requires stg_fintrust.stg_payments to exist (run stg_payments.sql first for full load).
MERGE stg_fintrust.stg_payments AS T
USING (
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
    i.installment_id IS NOT NULL AND i.loan_id = p.loan_id AS qc_installment_matches_loan,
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
   AND p.loan_id = i.loan_id
  WHERE p.loaded_at > (
    SELECT COALESCE(MAX(last_loaded_at), TIMESTAMP('1970-01-01'))
    FROM stg_fintrust.etl_watermark
    WHERE entity = 'payments'
  )
) AS S
ON T.payment_id = S.payment_id
WHEN MATCHED THEN
  UPDATE SET
    loan_id = S.loan_id,
    installment_id = S.installment_id,
    payment_date = S.payment_date,
    payment_amount = S.payment_amount,
    payment_channel = S.payment_channel,
    payment_channel_norm = S.payment_channel_norm,
    payment_status = S.payment_status,
    loaded_at = S.loaded_at,
    qc_installment_matches_loan = S.qc_installment_matches_loan,
    qc_unknown_installment = S.qc_unknown_installment,
    is_valid_for_metrics = S.is_valid_for_metrics,
    installment_due_date = S.installment_due_date,
    installment_status_at_source = S.installment_status_at_source,
    installment_was_overdue_at_payment = S.installment_was_overdue_at_payment
WHEN NOT MATCHED THEN
  INSERT (
    payment_id,
    loan_id,
    installment_id,
    payment_date,
    payment_amount,
    payment_channel,
    payment_channel_norm,
    payment_status,
    loaded_at,
    qc_installment_matches_loan,
    qc_unknown_installment,
    is_valid_for_metrics,
    installment_due_date,
    installment_status_at_source,
    installment_was_overdue_at_payment
  )
  VALUES (
    S.payment_id,
    S.loan_id,
    S.installment_id,
    S.payment_date,
    S.payment_amount,
    S.payment_channel,
    S.payment_channel_norm,
    S.payment_status,
    S.loaded_at,
    S.qc_installment_matches_loan,
    S.qc_unknown_installment,
    S.is_valid_for_metrics,
    S.installment_due_date,
    S.installment_status_at_source,
    S.installment_was_overdue_at_payment
  );
