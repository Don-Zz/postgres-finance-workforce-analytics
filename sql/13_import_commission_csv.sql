-- 13_import_commission_csv.sql
-- Import commission_2025.csv into commission_2025

TRUNCATE TABLE commission_2025_stage;

COPY commission_2025_stage
FROM '/path/to/data/commission_2025.csv'
WITH (FORMAT csv, HEADER true);


-- Sanity checks
SELECT COUNT(*) AS row_count
FROM commission_2025;

SELECT *
FROM commission_2025
ORDER BY commission_month_date, employee_name
LIMIT 10;


TRUNCATE TABLE commission_2025;

INSERT INTO commission_2025 (
  employee_order,
  employee_name,
  role_code,
  role_group,
  commission_year,
  commission_month,
  commission_month_date,
  commission_amount
)
SELECT
  NULLIF(employee_order,'')::numeric,
  NULLIF(employee_name,''),
  NULLIF(role_code,''),
  NULLIF(role_group,''),
  NULLIF(commission_year,'')::int,
  NULLIF(commission_month,'')::numeric::int,         -- <== kills the .0
  NULLIF(commission_month_date,'')::date,
  NULLIF(commission_amount,'')::numeric
FROM commission_2025_stage;


SELECT COUNT(*) FROM commission_2025;

SELECT commission_month, commission_month_date, employee_name, commission_amount
FROM commission_2025
ORDER BY commission_month_date, employee_name
LIMIT 10;