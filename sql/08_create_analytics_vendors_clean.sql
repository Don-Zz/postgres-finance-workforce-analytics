DROP TABLE IF EXISTS analytics.vendors_2025_clean;

CREATE TABLE analytics.vendors_2025_clean (
  vendor_id TEXT PRIMARY KEY,
  vendor_name TEXT,
  canonical_vendor_name TEXT,
  parent_vendor_name TEXT,
  category TEXT,
  department_owner TEXT,
  total_spend_2025 NUMERIC(12,2),
  avg_monthly_spend_2025 NUMERIC(12,2),
  payments_2025 INT,
  recurring_flag BOOLEAN,
  active_flag BOOLEAN,
  source TEXT,
  notes TEXT
);

INSERT INTO analytics.vendors_2025_clean (
  vendor_id,
  vendor_name,
  canonical_vendor_name,
  parent_vendor_name,
  category,
  department_owner,
  total_spend_2025,
  avg_monthly_spend_2025,
  payments_2025,
  recurring_flag,
  active_flag,
  source,
  notes
)
SELECT
  NULLIF(TRIM(vendor_id), '') AS vendor_id,
  NULLIF(TRIM(vendor_name), '') AS vendor_name,
  NULLIF(TRIM(canonical_vendor_name), '') AS canonical_vendor_name,
  NULLIF(TRIM(parent_vendor_name), '') AS parent_vendor_name,
  NULLIF(TRIM(category), '') AS category,
  NULLIF(TRIM(department_owner), '') AS department_owner,

  NULLIF(REGEXP_REPLACE(total_spend_2025, '[$,]', '', 'g'), '')::NUMERIC(12,2) AS total_spend_2025,
  NULLIF(REGEXP_REPLACE(avg_monthly_spend_2025, '[$,]', '', 'g'), '')::NUMERIC(12,2) AS avg_monthly_spend_2025,

  NULLIF(TRIM(payments_2025), '')::INT AS payments_2025,

  NULLIF(TRIM(recurring_flag), '')::BOOLEAN AS recurring_flag,
  NULLIF(TRIM(active_flag), '')::BOOLEAN AS active_flag,

  NULLIF(TRIM(source), '') AS source,
  NULLIF(TRIM(notes), '') AS notes
FROM raw.vendors_2025;


SELECT COUNT(*) AS rows FROM analytics.vendors_2025_clean;

SELECT
  SUM(total_spend_2025) AS total_spend_2025
FROM analytics.vendors_2025_clean;

SELECT *
FROM analytics.vendors_2025_clean
ORDER BY total_spend_2025 DESC
LIMIT 10;

SELECT COUNT(*) FROM raw.vendors_2025;
SELECT * FROM raw.vendors_2025 LIMIT 5;



-- confirm the column exists + see data type
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema='analytics'
  AND table_name='vendors_2025_clean'
ORDER BY ordinal_position;

-- check if values are null / sample
SELECT
  COUNT(*) AS rows,
  COUNT(total_spend_2025) AS non_null_total_spend,
  MIN(total_spend_2025) AS min_total_spend,
  MAX(total_spend_2025) AS max_total_spend,
  SUM(total_spend_2025) AS sum_total_spend
FROM analytics.vendors_2025_clean;

-- show top 5 (proves numbers exist)
SELECT vendor_name, total_spend_2025
FROM analytics.vendors_2025_clean
ORDER BY total_spend_2025 DESC
LIMIT 5;