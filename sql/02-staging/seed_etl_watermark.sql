-- Seeds or refreshes payments watermark from raw (run after raw load and staging build).
MERGE stg_fintrust.etl_watermark AS T
USING (
  SELECT
    'payments' AS entity,
    MAX(loaded_at) AS last_loaded_at,
    CURRENT_TIMESTAMP() AS updated_at
  FROM raw_fintrust.payments
) AS S
ON T.entity = S.entity
WHEN MATCHED THEN
  UPDATE SET
    last_loaded_at = S.last_loaded_at,
    updated_at = S.updated_at
WHEN NOT MATCHED THEN
  INSERT (entity, last_loaded_at, updated_at)
  VALUES (S.entity, S.last_loaded_at, S.updated_at);
