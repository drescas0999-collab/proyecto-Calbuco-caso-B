-- Base de conocimiento del agente (base conocimiento, servicio pgvector).
-- Uso:
--   docker compose exec -T pgvector psql -U rag -d conocimiento < sql/schema-conocimiento.sql

-- =====================================================================
-- 2. Base conocimiento (servicio pgvector)
-- =====================================================================

CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS conocimiento_caso_b (
  id        serial PRIMARY KEY,
  titulo    text NOT NULL UNIQUE,
  texto     text NOT NULL,
  embedding vector(3072) NOT NULL,  -- dimensión de gemini-embedding-2
  modelo    text NOT NULL DEFAULT 'gemini-embedding-2',
  cargado   timestamptz NOT NULL DEFAULT now()
);
