/*
FILE: 18_step5_fact_cost_monthly.sql
PROJECT: budgetdb finance warehouse
LAYER: analytics
STEP: 5

PURPOSE
- Create a single, consistent monthly “source of truth” for total company costs.
- Unify payroll + vendors + commission into one monthly fact view for 2025.
- This view is what dashboards, management UI, and AI query layers should use.

CREATES / UPDATES (OBJECTS)
- View: analytics.fact_cost_monthly_2025
- View: analytics.payroll_cost_2025_monthly
- View: analytics.vendors_cost_2025_monthly
- View: analytics.commission_cost_2025_monthly

DEPENDS ON
- analytics.dim_employee                  (Step 4)
- analytics.vendors_2025_clean            (existing vendors clean table)
- analytics.commission_2025_summary_monthly  (Step 2 summary view)

HOW TO RUN
- Run the entire file top-to-bottom.

VALIDATION QUERIES (RUN AFTER)
- SELECT * FROM analytics.fact_cost_monthly_2025 ORDER BY month_date;
- SELECT SUM(total_cost_monthly) FROM analytics.fact_cost_monthly_2025;
- Compare vendors totals vs source vendors_2025_clean if needed.

NOTES / DESIGN CHOICES
- Time grain is MONTH. Month key = month_date (YYYY-MM-01).
- Payroll monthly = annual salary / 12 + benefits (annual salary / 12 * benefits_rate).
- Vendors monthly uses monthly_cost if present; otherwise annual_cost/12.
- Commission monthly uses analytics.commission_2025_summary_monthly (already includes all commission dollars).
*/

BEGIN;

CREATE SCHEMA IF NOT EXISTS analytics;

-- 1) Payroll monthly cost from dim_employee (active employment window)
CREATE OR REPLACE VIEW analytics.payroll_cost_2025_monthly AS
SELECT
  d.month_start::date AS month_date,
  SUM(e.base_salary_annual / 12.0) AS payroll_salary_monthly,
  SUM((e.base_salary_annual / 12.0) * COALESCE(e.benefits_rate, 0)) AS payroll_benefits_monthly,
  SUM((e.base_salary_annual / 12.0) * (1 + COALESCE(e.benefits_rate, 0))) AS payroll_total_monthly
FROM analytics.dim_employee e
CROSS JOIN LATERAL (
  SELECT generate_series('2025-01-01'::date, '2025-12-01'::date, interval '1 month') AS month_start
) d
WHERE (e.start_date IS NULL OR e.start_date <= (d.month_start + interval '1 month' - interval '1 day')::date)
  AND (e.end_date   IS NULL OR e.end_date   >= d.month_start::date)
GROUP BY 1
ORDER BY 1;

-- Quick check for any cost-related columns in raw/analytics that we might have missed for the vendors view
SELECT table_schema, table_name, column_name
FROM information_schema.columns
WHERE table_schema IN ('raw','analytics')
  AND (
    column_name ILIKE '%cost%'
    OR column_name ILIKE '%amount%'
    OR column_name ILIKE '%spend%'
    OR column_name ILIKE '%annual%'
    OR column_name ILIKE '%monthly%'
  )
ORDER BY table_schema, table_name, ordinal_position;



-- 2) Vendors monthly cost (normalize to monthly)
-- 2) Vendors monthly cost (normalize to monthly)
-- SOURCE: analytics.vendors_2025_clean
-- This table is a vendor dimension + spend summary (no start/end dates).
-- We use avg_monthly_spend_2025 as the monthly cost for each month in 2025.
CREATE OR REPLACE VIEW analytics.vendors_cost_2025_monthly AS
WITH months AS (
  SELECT generate_series('2025-01-01'::date, '2025-12-01'::date, interval '1 month')::date AS month_date
),
vendor_norm AS (
  SELECT
    vendor_id,
    vendor_name,
    canonical_vendor_name,
    parent_vendor_name,
    category,
    department_owner,
    COALESCE(avg_monthly_spend_2025, 0) AS normalized_monthly_cost
  FROM analytics.vendors_2025_clean
)
SELECT
  m.month_date,
  SUM(vn.normalized_monthly_cost) AS vendors_total_monthly
FROM months m
CROSS JOIN vendor_norm vn
GROUP BY 1
ORDER BY 1;


-- 4) Unified monthly cost fact (the “single truth” view)
CREATE OR REPLACE VIEW analytics.fact_cost_monthly_2025 AS
SELECT
  p.month_date,
  COALESCE(p.payroll_total_monthly, 0) AS payroll_total_monthly,
  COALESCE(v.vendors_total_monthly, 0) AS vendors_total_monthly,
  COALESCE(c.commission_total_monthly, 0) AS commission_total_monthly,
  COALESCE(p.payroll_total_monthly, 0)
  + COALESCE(v.vendors_total_monthly, 0)
  + COALESCE(c.commission_total_monthly, 0) AS total_cost_monthly
FROM analytics.payroll_cost_2025_monthly p
LEFT JOIN analytics.vendors_cost_2025_monthly v
  ON v.month_date = p.month_date
LEFT JOIN analytics.commission_cost_2025_monthly c
  ON c.month_date = p.month_date
ORDER BY p.month_date;

COMMIT;



SELECT * FROM analytics.vendors_cost_2025_monthly ORDER BY month_date;


SELECT
  (SELECT SUM(avg_monthly_spend_2025) * 12 FROM analytics.vendors_2025_clean) AS vendors_year_expected,
  (SELECT SUM(vendors_total_monthly) FROM analytics.vendors_cost_2025_monthly) AS vendors_year_from_view;














/*
FILE: 18_step5_fact_cost_monthly.sql
PROJECT: budgetdb finance warehouse
LAYER: analytics
STEP: 5

PURPOSE
- Create a single, consistent monthly "source of truth" for total company costs in 2025.
- Unify payroll + vendors + commission into one monthly fact view.
- This baseline powers dashboards, management UI, and the scenario engine (Step 6).

CREATES / UPDATES (OBJECTS)
- View: analytics.payroll_cost_2025_monthly
- View: analytics.vendors_cost_2025_monthly
- View: analytics.commission_cost_2025_monthly
- View: analytics.fact_cost_monthly_2025

DEPENDS ON
- analytics.dim_employee                     (Step 4)
- analytics.vendors_2025_clean               (existing vendors clean table)
- analytics.commission_2025_summary_monthly  (Step 2/Step 5 input)

HOW TO RUN
- Run the entire file top-to-bottom (recommended).
- If your SQL runner gets weird with transactions, run WITHOUT the BEGIN/COMMIT (but this version is safe).

NOTES / DESIGN CHOICES
- Time grain is MONTH. Month key = month_date (YYYY-MM-01).
- Payroll monthly = annual salary / 12 + benefits (annual salary / 12 * benefits_rate).
- Vendors monthly uses avg_monthly_spend_2025 from analytics.vendors_2025_clean for every month in 2025.
- Commission monthly uses analytics.commission_2025_summary_monthly (already aggregated by month).
*/

BEGIN;

CREATE SCHEMA IF NOT EXISTS analytics;

-- ------------------------------------------------------------
-- 1) Payroll monthly cost from dim_employee (active employment window)
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW analytics.payroll_cost_2025_monthly AS
SELECT
  d.month_start::date AS month_date,
  SUM(e.base_salary_annual / 12.0) AS payroll_salary_monthly,
  SUM((e.base_salary_annual / 12.0) * COALESCE(e.benefits_rate, 0)) AS payroll_benefits_monthly,
  SUM((e.base_salary_annual / 12.0) * (1 + COALESCE(e.benefits_rate, 0))) AS payroll_total_monthly
FROM analytics.dim_employee e
CROSS JOIN LATERAL (
  SELECT generate_series('2025-01-01'::date, '2025-12-01'::date, interval '1 month') AS month_start
) d
WHERE (e.start_date IS NULL OR e.start_date <= (d.month_start + interval '1 month' - interval '1 day')::date)
  AND (e.end_date   IS NULL OR e.end_date   >= d.month_start::date)
GROUP BY 1
ORDER BY 1;


-- ------------------------------------------------------------
-- 2) Vendors monthly cost (normalize to monthly)
-- RULE: use avg_monthly_spend_2025 from analytics.vendors_2025_clean
-- (No monthly_cost / annual_cost columns in this table.)
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW analytics.vendors_cost_2025_monthly AS
WITH months AS (
  SELECT generate_series('2025-01-01'::date, '2025-12-01'::date, interval '1 month')::date AS month_date
),
vendor_norm AS (
  SELECT
    COALESCE(avg_monthly_spend_2025, 0) AS normalized_monthly_cost
  FROM analytics.vendors_2025_clean
)
SELECT
  m.month_date,
  SUM(vn.normalized_monthly_cost) AS vendors_total_monthly
FROM months m
CROSS JOIN vendor_norm vn
GROUP BY 1
ORDER BY 1;


-- ------------------------------------------------------------
-- 3) Commission monthly cost from the monthly summary view
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW analytics.commission_cost_2025_monthly AS
SELECT
  commission_month_date::date AS month_date,
  COALESCE(commission_total, 0)::numeric AS commission_total_monthly
FROM analytics.commission_2025_summary_monthly
ORDER BY 1;


-- ------------------------------------------------------------
-- 4) Unified monthly cost fact (the baseline “single truth” view)
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW analytics.fact_cost_monthly_2025 AS
SELECT
  p.month_date,
  COALESCE(p.payroll_total_monthly, 0)::numeric    AS payroll_total_monthly,
  COALESCE(v.vendors_total_monthly, 0)::numeric    AS vendors_total_monthly,
  COALESCE(c.commission_total_monthly, 0)::numeric AS commission_total_monthly,
  (
    COALESCE(p.payroll_total_monthly, 0)
    + COALESCE(v.vendors_total_monthly, 0)
    + COALESCE(c.commission_total_monthly, 0)
  )::numeric AS total_cost_monthly
FROM analytics.payroll_cost_2025_monthly p
LEFT JOIN analytics.vendors_cost_2025_monthly v
  ON v.month_date = p.month_date
LEFT JOIN analytics.commission_cost_2025_monthly c
  ON c.month_date = p.month_date
ORDER BY p.month_date;

COMMIT;

-- -----------------------------
-- Validation queries (run after)
-- -----------------------------
-- SELECT * FROM analytics.fact_cost_monthly_2025 ORDER BY month_date;
-- SELECT SUM(total_cost_monthly) FROM analytics.fact_cost_monthly_2025;

-- Vendors yearly cross-check (should match)
-- SELECT
--   (SELECT SUM(avg_monthly_spend_2025) * 12 FROM analytics.vendors_2025_clean) AS vendors_year_expected,
--   (SELECT SUM(vendors_total_monthly) FROM analytics.vendors_cost_2025_monthly) AS vendors_year_from_view;





SELECT to_regclass('analytics.fact_cost_monthly_2025') AS baseline_exists;
SELECT COUNT(*) FROM analytics.fact_cost_monthly_2025;