-- Pregunta 3: cartera al día vs cartera en mora por cohorte de originación (fecha corte en mart).
SELECT
  cohort_month,
  SUM(balance_current_amt) AS cartera_al_dia,
  SUM(balance_mora_amt) AS cartera_en_mora,
  COUNT(DISTINCT loan_id) AS loan_count
FROM dm_fintrust.vw_bi_portfolio_daily
GROUP BY cohort_month
ORDER BY cohort_month;
