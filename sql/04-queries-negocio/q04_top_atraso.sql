-- Pregunta 4: top 10 créditos con mayor atraso (días) y saldo pendiente programado abierto.
SELECT
  loan_id,
  city,
  segment,
  cohort_month,
  max_days_past_due,
  balance_total_scheduled_open AS saldo_pendiente_programado,
  balance_mora_amt,
  loan_status
FROM dm_fintrust.vw_bi_portfolio_daily
ORDER BY max_days_past_due DESC, balance_total_scheduled_open DESC
LIMIT 10;
