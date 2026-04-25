-- Raw layer: source-aligned tables (BigQuery).
CREATE SCHEMA IF NOT EXISTS raw_fintrust;

CREATE TABLE IF NOT EXISTS raw_fintrust.customers (
  customer_id STRING OPTIONS(description="Identificador único del cliente en FinTrust."),
  full_name STRING OPTIONS(description="Nombre completo del cliente."),
  city STRING OPTIONS(description="Ciudad declarada del cliente."),
  segment STRING OPTIONS(description="Segmento comercial (p. ej. Mass Market, Premium, SME)."),
  monthly_income NUMERIC OPTIONS(description="Ingreso mensual declarado del cliente (moneda local)."),
  created_at DATE OPTIONS(description="Fecha de creación/registro del cliente.")
);

CREATE TABLE IF NOT EXISTS raw_fintrust.loans (
  loan_id STRING OPTIONS(description="Identificador único del crédito/préstamo."),
  customer_id STRING OPTIONS(description="Identificador del cliente asociado al crédito."),
  origination_date DATE OPTIONS(description="Fecha de originación/desembolso del crédito."),
  principal_amount NUMERIC OPTIONS(description="Monto principal desembolsado del crédito."),
  annual_rate NUMERIC OPTIONS(description="Tasa nominal anual (fracción; p. ej. 0.24 = 24%)."),
  term_months INT64 OPTIONS(description="Plazo del crédito en meses."),
  loan_status STRING OPTIONS(description="Estado del crédito (p. ej. ACTIVE, CLOSED, DEFAULT)."),
  product_type STRING OPTIONS(description="Tipo/canal de producto (p. ej. Payroll, Digital, SME).")
);

CREATE TABLE IF NOT EXISTS raw_fintrust.installments (
  installment_id STRING OPTIONS(description="Identificador único de la cuota programada."),
  loan_id STRING OPTIONS(description="Identificador del crédito asociado a la cuota."),
  installment_number INT64 OPTIONS(description="Número secuencial de cuota (1..term_months)."),
  due_date DATE OPTIONS(description="Fecha de vencimiento de la cuota."),
  principal_due NUMERIC OPTIONS(description="Componente de capital programado para la cuota."),
  interest_due NUMERIC OPTIONS(description="Componente de interés programado para la cuota."),
  installment_status STRING OPTIONS(description="Estado de la cuota (p. ej. PAID, DUE, LATE, PARTIAL).")
);

CREATE TABLE IF NOT EXISTS raw_fintrust.payments (
  payment_id STRING OPTIONS(description="Identificador único del pago recibido."),
  loan_id STRING OPTIONS(description="Identificador del crédito al que se asocia el pago (fuente)."),
  installment_id STRING OPTIONS(description="Identificador de la cuota a la que se asocia el pago (fuente; puede ser inconsistente en la muestra)."),
  payment_date DATE OPTIONS(description="Fecha efectiva del pago."),
  payment_amount NUMERIC OPTIONS(description="Monto del pago recibido."),
  payment_channel STRING OPTIONS(description="Canal de pago reportado (p. ej. PSE, ACH, CASH, BRANCH)."),
  payment_status STRING OPTIONS(description="Estado del pago (p. ej. CONFIRMED, PENDING, REVERSED)."),
  loaded_at TIMESTAMP OPTIONS(description="Timestamp de carga/ingestión del registro de pago (para incrementalidad).")
);
