-- Pregunta 1: desembolso total por día, ciudad y segmento.
SELECT
  business_date AS origination_day,
  city,
  segment,
  total_disbursement,
  loan_count
FROM dm_fintrust.dm_fct_origination_daily
ORDER BY business_date, city, segment;
