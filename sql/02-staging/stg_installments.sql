CREATE OR REPLACE TABLE stg_fintrust.stg_installments AS
SELECT
  i.installment_id,
  i.loan_id,
  i.installment_number,
  i.due_date,
  i.principal_due,
  i.interest_due,
  i.principal_due + i.interest_due AS scheduled_total,
  i.installment_status,
  l.term_months,
  l.loan_status,
  l.customer_id,
  l.cohort_month,
  l.origination_date,
  l.loan_id IS NULL AS qc_orphan_loan,
  (l.loan_id IS NOT NULL
    AND (i.installment_number < 1 OR i.installment_number > l.term_months)) AS qc_installment_out_of_term
FROM raw_fintrust.installments i
LEFT JOIN stg_fintrust.stg_loans l ON i.loan_id = l.loan_id;
