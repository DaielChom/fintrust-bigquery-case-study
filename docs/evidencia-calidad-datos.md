# Evidencia de calidad de datos

## Validaciones automáticas (Python)

Tras el pipeline, `python/validations.py` (reglas puras) y `python/validations_bq.py` (consultas BigQuery) comprueban:

| Código | Descripción | Criterio |
|--------|-------------|----------|
| `COUNT_raw_fintrust_*` | Conteos en tablas raw | 35 clientes, 45 préstamos, 135 cuotas, 107 pagos |
| `STG_PAYMENTS_QUALITY` | Resumen `stg_fintrust.stg_payments` | Informa total, excluidos de métricas y bandera de cuota desconocida |

Ejecutar: `python python/pipeline.py` (requiere `GCP_PROJECT` y datos cargados).

## Reglas en staging (SQL)

| Tabla / campo | Uso |
|---------------|-----|
| `stg_customers.qc_missing_id` | Cliente sin `customer_id` |
| `stg_loans.qc_orphan_customer` | `customer_id` sin match en clientes |
| `stg_installments.qc_orphan_loan` | `loan_id` sin match en préstamos |
| `stg_installments.qc_installment_out_of_term` | Número de cuota fuera de `1..term_months` (p. ej. cuota 99 en préstamo a 10 meses) |
| `stg_payments.is_valid_for_metrics` | Filtro analítico (confirmado, monto positivo, cruce préstamo+cuota válido) |
| `stg_payments.qc_unknown_installment` | Pago sin cuota coincidente para el par (`loan_id`, `installment_id`) |

## Consultas manuales sugeridas

```sql
-- Pagos excluidos de métricas
SELECT payment_id, loan_id, installment_id, payment_status, payment_amount, qc_unknown_installment
FROM stg_fintrust.stg_payments
WHERE NOT is_valid_for_metrics;

-- Cuotas marcadas fuera de plazo contractual
SELECT * FROM stg_fintrust.stg_installments WHERE qc_installment_out_of_term;
```
