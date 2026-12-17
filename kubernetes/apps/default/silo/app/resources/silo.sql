-- Runs once, as the Postgres superuser, when postgres-init creates the silo database.
-- Silo's migrations create these, but vector is not a trusted extension, so the unprivileged silo role cannot.
CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS citext;
CREATE EXTENSION IF NOT EXISTS pg_trgm;
