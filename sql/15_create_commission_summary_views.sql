-- 15_create_commission_summary_views.sql
-- Step 2: Commission summary views (monthly + employee-month)
-- Source: analytics.commission_2025_joined_payroll



-- 1) Company-wide commission summary by month
DROP VIEW IF EXISTS analytics.commission_2025_summary_monthly;

CREATE VIEW analytics.commission_2025_summary_monthly AS
SELECT
  commission_year,
  commission_month,
  commission_month_date,

  SUM(commission_amount) AS commission_total,

  SUM(CASE WHEN join_status = 'MATCHED' THEN commission_amount ELSE 0 END) AS commission_total_matched,
  SUM(CASE WHEN join_status = 'UNMATCHED' THEN commission_amount ELSE 0 END) AS commission_total_unmatched,

  COUNT(*) AS rows_total,
  COUNT(*) FILTER (WHERE join_status = 'MATCHED') AS rows_matched,
  COUNT(*) FILTER (WHERE join_status = 'UNMATCHED') AS rows_unmatched,

  COUNT(DISTINCT employee_name) AS distinct_commission_names,
  COUNT(DISTINCT employee_id) FILTER (WHERE join_status = 'MATCHED') AS distinct_employees_matched

FROM analytics.commission_2025_joined_payroll
GROUP BY
  commission_year,
  commission_month,
  commission_month_date
ORDER BY
  commission_month_date;






DROP VIEW IF EXISTS analytics.commission_2025_summary_employee_monthly;

CREATE VIEW analytics.commission_2025_summary_employee_monthly AS
SELECT
  commission_year,
  commission_month,
  commission_month_date,

  employee_id,
  employee_name_clean,
  team,
  role_title,
  employment_type,

  SUM(commission_amount) AS commission_total,

  MIN(match_method) AS match_method,
  MIN(join_status) AS join_status,

  COUNT(*) AS rows_in_month

FROM analytics.commission_2025_joined_payroll
GROUP BY
  commission_year,
  commission_month,
  commission_month_date,
  employee_id,
  employee_name_clean,
  team,
  role_title,
  employment_type
ORDER BY
  commission_month_date,
  team NULLS LAST,
  employee_name_clean;




SELECT
  SUM(commission_total) AS total_commission_year,
  SUM(commission_total_unmatched) AS total_commission_unmatched_year
FROM analytics.commission_2025_summary_monthly;


-- Total commission from raw table (source)
SELECT SUM(commission_amount) AS total_from_raw
FROM commission_2025;

-- Total commission from joined view
SELECT SUM(commission_amount) AS total_from_joined
FROM analytics.commission_2025_joined_payroll;

-- Total commission from monthly summary
SELECT SUM(commission_total) AS total_from_summary
FROM analytics.commission_2025_summary_monthly;


SELECT
  employee_name,
  SUM(commission_amount) AS total_commission,
  COUNT(*) AS rows
FROM analytics.commission_2025_joined_payroll
WHERE join_status = 'UNMATCHED'
GROUP BY 1
ORDER BY total_commission DESC;


SELECT
  role_group,
  SUM(commission_amount) AS total_commission,
  COUNT(*) AS rows
FROM analytics.commission_2025_joined_payroll
GROUP BY 1
ORDER BY total_commission DESC;



-- Sales motion groups (closers vs setters vs other)
SELECT
  CASE
    WHEN LOWER(role_group) LIKE '%closer%' OR LOWER(role_code) LIKE '%closer%' THEN 'CLOSERS'
    WHEN LOWER(role_group) LIKE '%setter%' OR LOWER(role_group) LIKE '%sdr%' OR LOWER(role_code) LIKE '%sdr%' THEN 'SETTERS'
    ELSE 'OTHER'
  END AS sales_motion_group,
  SUM(commission_amount) AS total_commission,
  COUNT(*) AS rows
FROM analytics.commission_2025_joined_payroll
GROUP BY 1
ORDER BY total_commission DESC;


-- Sales motion groups (closers vs setters vs other) - UNMATCHED only
SELECT
  CASE
    WHEN LOWER(role_group) LIKE '%closer%' OR LOWER(role_code) LIKE '%closer%' THEN 'CLOSERS'
    WHEN LOWER(role_group) LIKE '%setter%' OR LOWER(role_group) LIKE '%sdr%' OR LOWER(role_code) LIKE '%sdr%' THEN 'SETTERS'
    ELSE 'OTHER'
  END AS sales_motion_group,
  SUM(commission_amount) AS total_commission,
  COUNT(*) AS rows
FROM analytics.commission_2025_joined_payroll
GROUP BY 1
ORDER BY total_commission DESC;


-- Check for specific employee (e.g. "Sample Employee")

SELECT *
FROM analytics.budget_master_clean
WHERE LOWER(first_name || ' ' || last_name) LIKE '%alex%ros%';


-- Unmatched commission rows by employee name patterns (e.g. "contract", "intern", "paypal", "end")
SELECT
  CASE
    WHEN LOWER(employee_name) LIKE '%contract%' THEN 'CONTRACT'
    WHEN LOWER(employee_name) LIKE '%int.%' OR LOWER(employee_name) LIKE '%intern%' THEN 'INTERN'
    WHEN LOWER(employee_name) LIKE '%paypal%' THEN 'PAYPAL_TAG'
    WHEN LOWER(employee_name) LIKE '%end%' THEN 'END_TAG'
    ELSE 'OTHER'
  END AS unmatched_type,
  COUNT(*) AS rows,
  SUM(commission_amount) AS total_commission
FROM analytics.commission_2025_joined_payroll
WHERE join_status = 'UNMATCHED'
GROUP BY 1
ORDER BY total_commission DESC;


-- Unmatched commission rows by role group
SELECT role_group, SUM(commission_amount) AS total_commission
FROM commission_2025
GROUP BY 1
ORDER BY total_commission DESC;