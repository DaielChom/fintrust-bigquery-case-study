CREATE OR REPLACE TABLE stg_fintrust.stg_customers AS
SELECT
  customer_id,
  TRIM(full_name) AS full_name,
  INITCAP(LOWER(TRIM(city))) AS city,
  TRIM(segment) AS segment,
  monthly_income,
  created_at,
  customer_id IS NULL OR TRIM(customer_id) = '' AS qc_missing_id
FROM raw_fintrust.customers;
