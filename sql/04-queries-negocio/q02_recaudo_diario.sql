-- Pregunta 2: recaudo diario total y recaudo aplicado a cuotas vencidas
-- (cuota con due_date estrictamente anterior a la fecha del pago).
WITH daily AS (
  SELECT
    payment_date,
    SUM(payment_amount) AS total_collections,
    SUM(
      IF(installment_was_overdue_at_payment, payment_amount, 0)
    ) AS collections_to_overdue_installments
  FROM dm_fintrust.dm_fct_payment_applied
  GROUP BY payment_date
)
SELECT
  payment_date,
  total_collections,
  collections_to_overdue_installments,
  SAFE_DIVIDE(
    collections_to_overdue_installments,
    NULLIF(total_collections, 0)
  ) AS share_collections_to_overdue
FROM daily
ORDER BY payment_date;
