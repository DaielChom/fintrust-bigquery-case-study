-- Table-level descriptions for BigQuery (raw layer).

ALTER TABLE raw_fintrust.customers
SET OPTIONS (description = "Raw source table: FinTrust customers (as delivered in the case data).");

ALTER TABLE raw_fintrust.loans
SET OPTIONS (description = "Raw source table: FinTrust loans/credits (as delivered in the case data).");

ALTER TABLE raw_fintrust.installments
SET OPTIONS (description = "Raw source table: scheduled installments per loan (as delivered in the case data).");

ALTER TABLE raw_fintrust.payments
SET OPTIONS (description = "Raw source table: received payments (includes anomalies for data quality validation; loaded_at supports incremental processing).");

