# Bonus: LLM sobre el proceso FinTrus

## Clasificación de anomalías de datos (sobre hallazgos ya calculados)

**Idea:** extender el output de validaciones a un formato tabular pequeño, por ejemplo `dq_signal` con columnas:

- `signal_code` (p. ej. `COUNT_raw_fintrust_payments`, `STG_PAYMENTS_QUALITY`)
- `metric_name`, `metric_value`, `threshold` (cuando aplique)
- `hint_sql` (ruta a un archivo SQL de diagnóstico ya versionado, no SQL dinámico)

**Rol del LLM:** asignar `priority` (P1–P3) y `theme` (referencial, recaudo, incrementalidad, canal) **solo** a partir de esos campos; salida validada contra un enum cerrado en código.

**Entregable:** CSV/JSON consumible por un tablero interno o un mensaje Slack draft (siempre con revisión humana antes de enviar).

---

## Límites explícitos del prototipo

- Sin PII en prompts: solo códigos, conteos, rutas de archivos y nombres de tablas.
- Sin ejecución de SQL generado por el modelo.
- Versionado: el prompt y el enum de `theme`/`priority` viven en el repo y se auditan como cualquier otro cambio.

## Esfuerzo estimado

2–3 días para un MVP: export JSON post-pipeline + router Q01–Q05 + una función de clasificación sobre `dq_signal` con enum cerrado.
