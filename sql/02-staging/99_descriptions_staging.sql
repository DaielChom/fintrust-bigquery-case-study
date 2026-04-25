-- Column and table descriptions for BigQuery (staging layer).

-- BigQuery can enforce per-table metadata update rate limits. To reduce pressure,
-- we group SET OPTIONS statements by table and keep this script as a final step.

ALTER TABLE stg_fintrust.etl_watermark
SET OPTIONS (description = "Control table for incremental loads (watermarks per entity).");
ALTER TABLE stg_fintrust.etl_watermark
ALTER COLUMN entity
SET OPTIONS (description = "Entity name tracked by the watermark (e.g., payments).");
ALTER TABLE stg_fintrust.etl_watermark
ALTER COLUMN last_loaded_at
SET OPTIONS (description = "Max loaded_at processed for the entity.");
ALTER TABLE stg_fintrust.etl_watermark
ALTER COLUMN updated_at
SET OPTIONS (description = "Timestamp when the watermark row was last updated.");

ALTER TABLE stg_fintrust.stg_customers
SET OPTIONS (description = "Customers with light standardization (names, city casing) and QC flags.");
ALTER TABLE stg_fintrust.stg_customers ALTER COLUMN customer_id
SET OPTIONS (description = "Customer identifier (source).");
ALTER TABLE stg_fintrust.stg_customers ALTER COLUMN full_name
SET OPTIONS (description = "Trimmed customer full name.");
ALTER TABLE stg_fintrust.stg_customers ALTER COLUMN city
SET OPTIONS (description = "Standardized city (InitCap).");
ALTER TABLE stg_fintrust.stg_customers ALTER COLUMN segment
SET OPTIONS (description = "Customer segment (source).");
ALTER TABLE stg_fintrust.stg_customers ALTER COLUMN monthly_income
SET OPTIONS (description = "Monthly income (source).");
ALTER TABLE stg_fintrust.stg_customers ALTER COLUMN created_at
SET OPTIONS (description = "Customer creation date (source).");
ALTER TABLE stg_fintrust.stg_customers ALTER COLUMN qc_missing_id
SET OPTIONS (description = "True when customer_id is null/blank.");

ALTER TABLE stg_fintrust.stg_loans
SET OPTIONS (description = "Loans enriched with cohort_month and QC flags (orphan customer).");
ALTER TABLE stg_fintrust.stg_loans ALTER COLUMN loan_id
SET OPTIONS (description = "Loan identifier (source).");
ALTER TABLE stg_fintrust.stg_loans ALTER COLUMN customer_id
SET OPTIONS (description = "Customer identifier (source).");
ALTER TABLE stg_fintrust.stg_loans ALTER COLUMN origination_date
SET OPTIONS (description = "Origination/disbursement date (source).");
ALTER TABLE stg_fintrust.stg_loans ALTER COLUMN cohort_month
SET OPTIONS (description = "Cohort month derived from origination_date (DATE_TRUNC to MONTH).");
ALTER TABLE stg_fintrust.stg_loans ALTER COLUMN principal_amount
SET OPTIONS (description = "Disbursed principal amount (source).");
ALTER TABLE stg_fintrust.stg_loans ALTER COLUMN annual_rate
SET OPTIONS (description = "Annual nominal rate (fraction; e.g. 0.24 = 24%).");
ALTER TABLE stg_fintrust.stg_loans ALTER COLUMN term_months
SET OPTIONS (description = "Loan term in months (source).");
ALTER TABLE stg_fintrust.stg_loans ALTER COLUMN loan_status
SET OPTIONS (description = "Loan status (source).");
ALTER TABLE stg_fintrust.stg_loans ALTER COLUMN product_type
SET OPTIONS (description = "Product type/channel (source).");
ALTER TABLE stg_fintrust.stg_loans ALTER COLUMN qc_orphan_customer
SET OPTIONS (description = "True when customer_id does not exist in stg_customers.");

ALTER TABLE stg_fintrust.stg_installments
SET OPTIONS (description = "Installments enriched with loan attributes, scheduled_total and QC flags.");
ALTER TABLE stg_fintrust.stg_installments ALTER COLUMN installment_id
SET OPTIONS (description = "Installment identifier (source).");
ALTER TABLE stg_fintrust.stg_installments ALTER COLUMN loan_id
SET OPTIONS (description = "Loan identifier (source).");
ALTER TABLE stg_fintrust.stg_installments ALTER COLUMN installment_number
SET OPTIONS (description = "Installment sequence number (source).");
ALTER TABLE stg_fintrust.stg_installments ALTER COLUMN due_date
SET OPTIONS (description = "Installment due date (source).");
ALTER TABLE stg_fintrust.stg_installments ALTER COLUMN principal_due
SET OPTIONS (description = "Scheduled principal due for the installment (source).");
ALTER TABLE stg_fintrust.stg_installments ALTER COLUMN interest_due
SET OPTIONS (description = "Scheduled interest due for the installment (source).");
ALTER TABLE stg_fintrust.stg_installments ALTER COLUMN scheduled_total
SET OPTIONS (description = "principal_due + interest_due.");
ALTER TABLE stg_fintrust.stg_installments ALTER COLUMN installment_status
SET OPTIONS (description = "Installment status (source).");
ALTER TABLE stg_fintrust.stg_installments ALTER COLUMN term_months
SET OPTIONS (description = "Loan term in months (from stg_loans).");
ALTER TABLE stg_fintrust.stg_installments ALTER COLUMN loan_status
SET OPTIONS (description = "Loan status (from stg_loans).");
ALTER TABLE stg_fintrust.stg_installments ALTER COLUMN customer_id
SET OPTIONS (description = "Customer id (from stg_loans).");
ALTER TABLE stg_fintrust.stg_installments ALTER COLUMN cohort_month
SET OPTIONS (description = "Loan cohort month (from stg_loans).");
ALTER TABLE stg_fintrust.stg_installments ALTER COLUMN origination_date
SET OPTIONS (description = "Loan origination date (from stg_loans).");
ALTER TABLE stg_fintrust.stg_installments ALTER COLUMN qc_orphan_loan
SET OPTIONS (description = "True when loan_id does not exist in stg_loans.");
ALTER TABLE stg_fintrust.stg_installments ALTER COLUMN qc_installment_out_of_term
SET OPTIONS (description = "True when installment_number is outside 1..term_months for the loan.");

ALTER TABLE stg_fintrust.stg_payments
SET OPTIONS (description = "Payments enriched with installment join, channel normalization and metric eligibility flags.");
ALTER TABLE stg_fintrust.stg_payments ALTER COLUMN payment_id
SET OPTIONS (description = "Payment identifier (source).");
ALTER TABLE stg_fintrust.stg_payments ALTER COLUMN loan_id
SET OPTIONS (description = "Loan identifier associated to the payment (source).");
ALTER TABLE stg_fintrust.stg_payments ALTER COLUMN installment_id
SET OPTIONS (description = "Installment identifier associated to the payment (source; may be inconsistent).");
ALTER TABLE stg_fintrust.stg_payments ALTER COLUMN payment_date
SET OPTIONS (description = "Payment date (source).");
ALTER TABLE stg_fintrust.stg_payments ALTER COLUMN payment_amount
SET OPTIONS (description = "Payment amount (source).");
ALTER TABLE stg_fintrust.stg_payments ALTER COLUMN payment_channel
SET OPTIONS (description = "Payment channel (source; may be null).");
ALTER TABLE stg_fintrust.stg_payments ALTER COLUMN payment_channel_norm
SET OPTIONS (description = "Normalized payment channel (upper/trim; null -> UNKNOWN).");
ALTER TABLE stg_fintrust.stg_payments ALTER COLUMN payment_status
SET OPTIONS (description = "Payment status (source).");
ALTER TABLE stg_fintrust.stg_payments ALTER COLUMN loaded_at
SET OPTIONS (description = "Ingestion timestamp (source), used for incremental loads.");
ALTER TABLE stg_fintrust.stg_payments ALTER COLUMN qc_installment_matches_loan
SET OPTIONS (description = "True when the payment joins an installment and its loan_id matches.");
ALTER TABLE stg_fintrust.stg_payments ALTER COLUMN qc_unknown_installment
SET OPTIONS (description = "True when the payment does not join any installment for (loan_id, installment_id).");
ALTER TABLE stg_fintrust.stg_payments ALTER COLUMN is_valid_for_metrics
SET OPTIONS (description = "Eligibility for analytics: CONFIRMED, amount>0, and consistent installment join.");
ALTER TABLE stg_fintrust.stg_payments ALTER COLUMN installment_due_date
SET OPTIONS (description = "Due date of the matched installment (null if no match).");
ALTER TABLE stg_fintrust.stg_payments ALTER COLUMN installment_status_at_source
SET OPTIONS (description = "Installment status from source table (null if no match).");
ALTER TABLE stg_fintrust.stg_payments ALTER COLUMN installment_was_overdue_at_payment
SET OPTIONS (description = "True when payment_date > installment_due_date (null if no installment match).");

