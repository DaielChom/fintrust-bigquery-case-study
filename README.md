# IDE-001 FinTrust — caso práctico Data Engineer

Solución mínima de **ELT sobre BigQuery** para originación, recaudo y cartera de microcréditos FinTrust: capas `raw_fintrust` → `stg_fintrust` → `dm_fintrust`, consultas de negocio y automatización en Python.

## Requisitos

- Proyecto **Google Cloud** con API **BigQuery** habilitada.
- Cuenta de servicio o `gcloud auth application-default login` con permisos de editor de datos en el proyecto.
- Python **3.11+** (probado con 3.13).

## Configuración

```bash
export GCP_PROJECT=tu-proyecto-gcp
# opcional: copiar .env.example a .env y definir GCP_PROJECT=
pip install -r python/requirements.txt
```

## Orden de ejecución (SQL)

1. `sql/01-raw/create_raw_tables.sql` — datasets/tablas raw.
2. `sql/01-raw/insert_data_raw_tables.sql` — carga de muestra (**ejecutar una sola vez** por entorno; repetir duplica filas).
3. `sql/02-staging/*.sql` y `sql/03-analytics/*.sql` — ver orden en `sql/pipeline_manifest.json`.
4. `sql/04-queries-negocio/q01_*.sql` … `q05_*.sql` — preguntas de negocio.

## Pipeline automatizado (Python)

Desde la raíz del repositorio:

```bash
export GCP_PROJECT=tu-proyecto-gcp
python python/pipeline.py
```

El script ejecuta los pasos del manifiesto y corre validaciones de conteo en raw + un resumen de calidad en `stg_payments`.

Nota: al aplicar descripciones de columnas en BigQuery (`ALTER COLUMN ... SET OPTIONS`), puede ocurrir un rate limit temporal (“too many table update operations”). El pipeline reintenta automáticamente con backoff.

### Tests

```bash
cd python && python3 -m pytest
```

## Estructura del repositorio

| Ruta | Contenido |
|------|-----------|
| `sql/01-raw/` | DDL y carga raw |
| `sql/02-staging/` | Limpieza, flags QC, watermark e incremental de ejemplo |
| `sql/03-analytics/` | Data mart y vista BI |
| `sql/04-queries-negocio/` | Consultas Q01–Q05 |
| `python/` | `pipeline.py`, `validations.py`, cliente BigQuery |
| `docs/` | Decisiones técnicas y evidencia de calidad |

## Uso de IA

Parte del código SQL, Python y documentación fue asistida por herramientas de IA (Cursor); la revisión de reglas de negocio, nombres de datasets y validación en BigQuery corresponde al mantenedor del repositorio.

## Referencia del caso

Especificación y datos de muestra: PDFs en `docs/` (`caso-practico-ingeniero-datos.md.pdf`, `datos-caso-practico-ingeniero-datos.md.pdf`).
