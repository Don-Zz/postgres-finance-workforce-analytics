TRUNCATE TABLE raw.payroll_master;

COPY raw.payroll_master
FROM '/path/to/data/payroll_data.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', QUOTE '"', ESCAPE '"');







SELECT COUNT(*) FROM raw.budget_master;

SELECT current_database() AS db, current_user AS user, NOW() AS now;

SELECT schema_name
FROM information_schema.schemata
WHERE schema_name IN ('raw','analytics')
ORDER BY schema_name;

-- Check table exists
SELECT to_regclass('raw.budget_master') AS budget_master_table;

TRUNCATE TABLE raw.budget_master;

COPY raw.budget_master
FROM '/path/to/data/Budget_Data_Master_COMPLETE_FIXED - All_data.csv'
WITH (
  FORMAT csv,
  HEADER true,
  DELIMITER ',',
  QUOTE '"',
  ESCAPE '"'
);

SELECT COUNT(*) FROM raw.budget_master;


SELECT
  column_name,
  data_type
FROM information_schema.columns
WHERE table_schema = 'raw'
  AND table_name = 'budget_master'
ORDER BY ordinal_position;


TRUNCATE TABLE raw.budget_master;

COPY raw.budget_master
FROM '/path/to/data/Budget_Data_Master_COMPLETE_FIXED - All_data.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', QUOTE '"', ESCAPE '"');

SELECT COUNT(*) FROM raw.budget_master;

SELECT *
FROM raw.budget_master
LIMIT 10;