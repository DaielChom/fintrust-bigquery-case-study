# Decisiones técnicas y supuestos

## Plataforma

- Modelo orientado a **BigQuery** (tipos `STRING`, `NUMERIC`, `DATE`, `TIMESTAMP`). Los scripts usan nombres de dataset calificados (`raw_fintrust`, `stg_fintrust`, `dm_fintrust`) dentro del proyecto configurado en `GCP_PROJECT`.

## Fecha de corte analítica

- La foto de cartera (`dm_loan_portfolio_snapshot` y `vw_bi_portfolio_daily`) usa **`DATE '2025-04-30'`** como `as_of_date`, alineada con el calendario de cuotas y pagos de la muestra.

## Definiciones de negocio

### Desembolso

- Suma de `principal_amount` por `origination_date`, ciudad y segmento del cliente (`dm_fct_origination_daily`). Se excluyen préstamos con cliente huérfano en staging (`qc_orphan_customer`).

### Recaudo y “pago a vencido”

- **Recaudo analítico**: solo pagos `payment_status = 'CONFIRMED'`, monto `> 0`, con **cruce válido** préstamo + cuota en `stg_installments` (`is_valid_for_metrics`).
- **Aplicado a cuota vencida**: `payment_date > installment.due_date` (`installment_was_overdue_at_payment`). No se modela aplicación parcial contable por componente capital/interés.

### Cartera al día vs mora

- Sobre cuotas **no** `PAID`, excluyendo cuotas con flags QC de préstamo huérfano o número de cuota fuera de `term_months`.
- **Mora**: cuota con `due_date < as_of_date` y saldo programado no pagado (monto = `principal_due + interest_due`).
- **Al día**: cuota con `due_date >= as_of_date` y aún no `PAID`. `PARTIAL` en el pasado se trata como saldo en mora al usar el total programado de la cuota.

### Saldo pendiente y atraso (Top 10)

- **Saldo pendiente programado abierto**: suma de lo anterior (mora + vigente futuro no pagado).
- **Atraso**: máximo `DATE_DIFF(as_of_date, due_date, DAY)` entre cuotas no `PAID` con `due_date < as_of_date`.

## Incrementalidad

- Columna `loaded_at` en `raw_fintrust.payments`.
- Tabla `stg_fintrust.etl_watermark` con `last_loaded_at` por entidad (`payments`), actualizada vía `seed_etl_watermark.sql` al final del pipeline (máximo `loaded_at` en raw).
- Ejemplo de **MERGE** incremental: `sql/02-staging/stg_payments_incremental_merge.sql` (no está en el manifiesto por defecto; el manifiesto hace **CTAS completo** de `stg_payments` adecuado al volumen de muestra).

## Buenas prácticas aplicadas

### Logging (Python) en lugar de `print`

- **Trazabilidad**: `logging` agrega **nivel** (INFO/ERROR), **timestamp** y **origen** (logger name), lo que facilita auditar ejecuciones del pipeline.
- **Operación**: en producción, los logs se integran naturalmente con Cloud Logging/observabilidad; `print` termina siendo salida sin estructura y difícil de filtrar.
- **Control por configuración**: el nivel se ajusta sin tocar código (p. ej. `LOG_LEVEL=DEBUG`), permitiendo más detalle solo cuando se necesita.
- **Convención**: se evita mezclar stdout/stderr manualmente; los errores quedan claramente en nivel ERROR.

En este repo, `python/pipeline.py` usa `logging` con un formato consistente y niveles `INFO`/`ERROR`.

### Documentación de tablas/columnas en BigQuery

- **Gobernanza**: descripciones en metadata habilitan “self-service analytics” (analistas entienden campos sin leer SQL).
- **BI y descubribilidad**: herramientas y catálogos (Looker/Power BI/Dataplex/Data Catalog) muestran descripciones, reduciendo ambigüedad y errores de interpretación.
- **Mantenibilidad**: facilita el handoff; los cambios en modelos tienen un lugar explícito donde documentarse (DDL/ALTER OPTIONS) y se vuelve revisable en PRs.
- **Separación de responsabilidades**: la lógica está en `stg_*/dm_*` y la **semántica** se fija en OPTIONS, evitando depender de documentación externa desactualizada.

Implementación en este repo:

- **Raw**: descripciones en el `CREATE TABLE` vía `OPTIONS(description=...)`.
- **Staging/DM**: scripts de metadata separados para no ensuciar el SQL transformacional:
  - `sql/02-staging/99_descriptions_staging.sql`
  - `sql/03-analytics/99_descriptions_analytics.sql`

## Errores y monitoreo (productivo)

- En producción se recomienda: Cloud Composer / Workflows / Cloud Run programado, tablas de auditoría de ejecución, alertas sobre `COUNTIF(NOT is_valid_for_metrics)` y dashboards de Data Quality en Looker Studio.

## Riesgos conocidos

- Los `INSERT` raw no son idempotentes.
- Reglas de cartera simplificadas respecto a un subledger real (sin capital vivo amortizado día a día).
- Pagos anómalos de la muestra (cuota inexistente, canal NULL, montos cero) quedan excluidos de métricas pero visibles en staging.
