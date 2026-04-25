-- Staging schema and ETL watermark for incremental loads (payments.loaded_at).
CREATE SCHEMA IF NOT EXISTS stg_fintrust;

CREATE TABLE IF NOT EXISTS stg_fintrust.etl_watermark (
  entity STRING NOT NULL,
  last_loaded_at TIMESTAMP,
  updated_at TIMESTAMP
);
