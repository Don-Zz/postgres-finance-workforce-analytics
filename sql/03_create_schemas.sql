CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS analytics;


SELECT schema_name
FROM information_schema.schemata
WHERE schema_name IN ('raw','analytics');