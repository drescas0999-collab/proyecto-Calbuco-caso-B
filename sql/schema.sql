-- Esquema de datos del caso B de Calbuco (base calbuco, servicio postgres).
-- Datos sintéticos. Todas las sentencias se pueden repetir sin borrar datos (IF NOT EXISTS).
-- Uso:
--   docker compose exec postgres createdb -U n8n calbuco
--   docker compose exec -T postgres psql -U n8n -d calbuco < sql/schema.sql
-- La base de conocimiento (servicio pgvector) está en sql/schema-conocimiento.sql.

-- =====================================================================
-- 1. Base calbuco (servicio postgres)
-- =====================================================================

-- Un registro por documento recibido (factura, orden de compra o nota de crédito).
CREATE TABLE IF NOT EXISTS aprobaciones (
  id                 int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  folio              text,
  proveedor          text,
  tipo_documento     text,
  monto_total        numeric(12, 0) CHECK (monto_total IS NULL OR monto_total >= 0),
  estado             text NOT NULL CHECK (estado IN ('Aprobado', 'Pendiente', 'Contingencia', 'Cerrado')),
  motivo             text,
  fecha_registro     timestamptz NOT NULL DEFAULT now(),
  fecha_aviso        timestamptz,
  fecha_recordatorio timestamptz,
  recordatorios      int NOT NULL DEFAULT 0,
  correos_repetidos  int NOT NULL DEFAULT 0,
  decision           text CHECK (decision IN ('Aprobada', 'Rechazada')),
  decidido_por       text,
  fecha_decision     timestamptz,
  CONSTRAINT aprobaciones_folio_proveedor_key UNIQUE (folio, proveedor)  -- evita duplicados
);

-- Datos del adjunto: el archivo no se guarda, solo su nombre, su tipo y su huella SHA-256.
ALTER TABLE aprobaciones
  ADD COLUMN IF NOT EXISTS adjunto_nombre text,
  ADD COLUMN IF NOT EXISTS adjunto_tipo   text,
  ADD COLUMN IF NOT EXISTS adjunto_huella text;

-- Identificador del caso (CB-<número de ejecución>), el mismo que usa registro_logs.
ALTER TABLE aprobaciones ADD COLUMN IF NOT EXISTS caso_id text;
CREATE INDEX IF NOT EXISTS aprobaciones_caso_id_idx ON aprobaciones (caso_id);

-- Un registro por paso del workflow, también cuando el caso se rechaza o falla.
CREATE TABLE IF NOT EXISTS registro_logs (
  id         serial PRIMARY KEY,
  caso_id    text NOT NULL,
  paso       text NOT NULL,
  dato_clave text,
  creado_en  timestamptz NOT NULL DEFAULT now()
);
-- Bases creadas antes con «timestamp» sin zona: corregir sin perder datos (n8n mostraba la hora corrida).
-- ALTER TABLE registro_logs ALTER COLUMN creado_en TYPE timestamptz USING creado_en AT TIME ZONE 'UTC';
CREATE INDEX IF NOT EXISTS registro_logs_caso_id_idx ON registro_logs (caso_id);

-- Trazabilidad: historia completa de un caso.
-- SELECT paso, dato_clave, creado_en FROM registro_logs WHERE caso_id = 'CB-123' ORDER BY id;
