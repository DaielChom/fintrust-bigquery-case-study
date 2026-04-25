-- Column and table descriptions for BigQuery (analytics layer).

ALTER TABLE dm_fintrust.dm_fct_payment_applied
SET OPTIONS (description = "Fact table: valid confirmed payments with loan/customer dimensions for daily collections and overdue analysis.");
ALTER TABLE dm_fintrust.dm_fct_payment_applied ALTER COLUMN payment_id
SET OPTIONS (description = "Payment identifier.");
ALTER TABLE dm_fintrust.dm_fct_payment_applied ALTER COLUMN payment_date
SET OPTIONS (description = "Payment date.");
ALTER TABLE dm_fintrust.dm_fct_payment_applied ALTER COLUMN payment_amount
SET OPTIONS (description = "Payment amount (valid/confirmed only).");
ALTER TABLE dm_fintrust.dm_fct_payment_applied ALTER COLUMN installment_was_overdue_at_payment
SET OPTIONS (description = "True when the installment due_date is strictly before payment_date.");
ALTER TABLE dm_fintrust.dm_fct_payment_applied ALTER COLUMN loan_id
SET OPTIONS (description = "Loan identifier.");
ALTER TABLE dm_fintrust.dm_fct_payment_applied ALTER COLUMN customer_id
SET OPTIONS (description = "Customer identifier for the loan.");
ALTER TABLE dm_fintrust.dm_fct_payment_applied ALTER COLUMN city
SET OPTIONS (description = "Customer city (standardized in staging).");
ALTER TABLE dm_fintrust.dm_fct_payment_applied ALTER COLUMN segment
SET OPTIONS (description = "Customer segment.");
ALTER TABLE dm_fintrust.dm_fct_payment_applied ALTER COLUMN cohort_month
SET OPTIONS (description = "Loan cohort month (DATE_TRUNC(origination_date, MONTH)).");
ALTER TABLE dm_fintrust.dm_fct_payment_applied ALTER COLUMN origination_date
SET OPTIONS (description = "Loan origination date.");
ALTER TABLE dm_fintrust.dm_fct_payment_applied ALTER COLUMN product_type
SET OPTIONS (description = "Loan product/channel.");
ALTER TABLE dm_fintrust.dm_fct_payment_applied ALTER COLUMN loan_status
SET OPTIONS (description = "Loan status at source.");
ALTER TABLE dm_fintrust.dm_fct_payment_applied ALTER COLUMN payment_channel_norm
SET OPTIONS (description = "Normalized payment channel.");

ALTER TABLE dm_fintrust.dm_fct_origination_daily
SET OPTIONS (description = "Fact table: daily disbursement totals by city and segment.");
ALTER TABLE dm_fintrust.dm_fct_origination_daily ALTER COLUMN business_date
SET OPTIONS (description = "Origination date (day) used as business date.");
ALTER TABLE dm_fintrust.dm_fct_origination_daily ALTER COLUMN city
SET OPTIONS (description = "Customer city (standardized).");
ALTER TABLE dm_fintrust.dm_fct_origination_daily ALTER COLUMN segment
SET OPTIONS (description = "Customer segment.");
ALTER TABLE dm_fintrust.dm_fct_origination_daily ALTER COLUMN total_disbursement
SET OPTIONS (description = "Sum of principal_amount for loans originated on business_date.");
ALTER TABLE dm_fintrust.dm_fct_origination_daily ALTER COLUMN loan_count
SET OPTIONS (description = "Number of loans originated on business_date.");

ALTER TABLE dm_fintrust.dm_loan_portfolio_snapshot
SET OPTIONS (description = "Loan-level portfolio snapshot as of a fixed as_of_date (see docs). Balances are scheduled amounts not yet PAID.");
ALTER TABLE dm_fintrust.dm_loan_portfolio_snapshot ALTER COLUMN loan_id
SET OPTIONS (description = "Loan identifier.");
ALTER TABLE dm_fintrust.dm_loan_portfolio_snapshot ALTER COLUMN customer_id
SET OPTIONS (description = "Customer identifier.");
ALTER TABLE dm_fintrust.dm_loan_portfolio_snapshot ALTER COLUMN cohort_month
SET OPTIONS (description = "Loan cohort month.");
ALTER TABLE dm_fintrust.dm_loan_portfolio_snapshot ALTER COLUMN origination_date
SET OPTIONS (description = "Loan origination date.");
ALTER TABLE dm_fintrust.dm_loan_portfolio_snapshot ALTER COLUMN principal_amount
SET OPTIONS (description = "Loan principal amount.");
ALTER TABLE dm_fintrust.dm_loan_portfolio_snapshot ALTER COLUMN loan_status
SET OPTIONS (description = "Loan status.");
ALTER TABLE dm_fintrust.dm_loan_portfolio_snapshot ALTER COLUMN product_type
SET OPTIONS (description = "Loan product/channel.");
ALTER TABLE dm_fintrust.dm_loan_portfolio_snapshot ALTER COLUMN balance_mora_amt
SET OPTIONS (description = "Scheduled open balance for installments with due_date < as_of_date (non-PAID).");
ALTER TABLE dm_fintrust.dm_loan_portfolio_snapshot ALTER COLUMN balance_current_amt
SET OPTIONS (description = "Scheduled open balance for installments with due_date >= as_of_date (non-PAID).");
ALTER TABLE dm_fintrust.dm_loan_portfolio_snapshot ALTER COLUMN max_days_past_due
SET OPTIONS (description = "Max days past due among open non-PAID installments with due_date < as_of_date.");
ALTER TABLE dm_fintrust.dm_loan_portfolio_snapshot ALTER COLUMN balance_total_scheduled_open
SET OPTIONS (description = "balance_mora_amt + balance_current_amt.");
ALTER TABLE dm_fintrust.dm_loan_portfolio_snapshot ALTER COLUMN as_of_date
SET OPTIONS (description = "Snapshot cut-off date used to classify installments (fixed).");

ALTER VIEW dm_fintrust.vw_bi_portfolio_daily
SET OPTIONS (description = "Wide BI-ready dataset (grain: loan_id) combining portfolio snapshot, customer dimensions and collections aggregates.");

