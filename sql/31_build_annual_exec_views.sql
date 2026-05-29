-- =========================================================
-- 31_build_annual_exec_views.sql
-- Annual executive-ready views
-- =========================================================


-- =========================================================
-- A) Annual total spend summary
-- =========================================================
DROP VIEW IF EXISTS analytics.v_annual_total_spend;

CREATE VIEW analytics.v_annual_total_spend AS
SELECT
    ROUND(SUM(amount), 2) AS total_spend,
    ROUND(SUM(CASE WHEN cost_category = 'Payroll' THEN amount ELSE 0 END), 2) AS payroll_spend,
    ROUND(SUM(CASE WHEN cost_category = 'Vendors' THEN amount ELSE 0 END), 2) AS vendor_spend,
    ROUND(SUM(CASE WHEN cost_category = 'Commissions' THEN amount ELSE 0 END), 2) AS commission_spend,
    ROUND(SUM(CASE WHEN cost_category = 'T&E' THEN amount ELSE 0 END), 2) AS te_spend
FROM analytics.fact_cost_monthly_2025;


-- =========================================================
-- B) Annual spend by category
-- =========================================================
DROP VIEW IF EXISTS analytics.v_annual_spend_by_category;

CREATE VIEW analytics.v_annual_spend_by_category AS
SELECT
    cost_category,
    ROUND(SUM(amount), 2) AS total_spend
FROM analytics.fact_cost_monthly_2025
GROUP BY cost_category
ORDER BY total_spend DESC;


-- =========================================================
-- C) Annual spend by category + subcategory
-- =========================================================
DROP VIEW IF EXISTS analytics.v_annual_spend_by_subcategory;

CREATE VIEW analytics.v_annual_spend_by_subcategory AS
SELECT
    cost_category,
    cost_subcategory,
    ROUND(SUM(amount), 2) AS total_spend
FROM analytics.fact_cost_monthly_2025
GROUP BY cost_category, cost_subcategory
ORDER BY total_spend DESC;


-- =========================================================
-- D) Annual T&E breakdown
-- =========================================================
DROP VIEW IF EXISTS analytics.v_annual_te_breakdown;

CREATE VIEW analytics.v_annual_te_breakdown AS
SELECT
    cost_subcategory AS te_category,
    ROUND(SUM(amount), 2) AS total_spend
FROM analytics.fact_cost_monthly_2025
WHERE cost_category = 'T&E'
GROUP BY cost_subcategory
ORDER BY total_spend DESC;


-- =========================================================
-- E) Annual vendor dashboard
-- Safe version using current available columns
-- =========================================================
DROP VIEW IF EXISTS analytics.v_annual_vendor_dashboard;

CREATE VIEW analytics.v_annual_vendor_dashboard AS
SELECT
    vendor_name,
    department_owner,
    category,
    ROUND(total_spend_2025, 2) AS total_spend_2025,
    ROUND(avg_monthly_spend_2025, 2) AS avg_monthly_spend_2025,
    'Unknown' AS usage_status,
    'Needs Review' AS cancel_candidate_flag
FROM analytics.vendors_2025_clean
ORDER BY total_spend_2025 DESC, vendor_name;


-- =========================================================
-- F) Annual cost per employee
-- Uses distinct employees from dim_employee
-- =========================================================
DROP VIEW IF EXISTS analytics.v_annual_cost_per_employee;

CREATE VIEW analytics.v_annual_cost_per_employee AS
WITH annual_totals AS (
    SELECT
        ROUND(SUM(amount), 2) AS total_spend
    FROM analytics.fact_cost_monthly_2025
),
employee_totals AS (
    SELECT
        COUNT(DISTINCT employee_id) AS total_employees
    FROM analytics.dim_employee
)
SELECT
    a.total_spend,
    e.total_employees,
    ROUND(
        CASE
            WHEN e.total_employees = 0 THEN NULL
            ELSE a.total_spend / e.total_employees
        END,
        2
    ) AS annual_cost_per_employee
FROM annual_totals a
CROSS JOIN employee_totals e;





-- 1. Annual total spend
SELECT *
FROM analytics.v_annual_total_spend;


-- 2. Annual spend by category
SELECT *
FROM analytics.v_annual_spend_by_category;

-- 3. Annual spend by subcategory
SELECT *
FROM analytics.v_annual_spend_by_subcategory;

--4. Annual T&E breakdown
SELECT *
FROM analytics.v_annual_te_breakdown;

-- 5. Annual vendor dashboard
SELECT *
FROM analytics.v_annual_vendor_dashboard
LIMIT 25;

-- 6. Annual cost per employee
SELECT *
FROM analytics.v_annual_cost_per_employee;




SELECT * FROM analytics.v_annual_total_spend;
SELECT * FROM analytics.v_annual_spend_by_category;
SELECT * FROM analytics.v_annual_spend_by_subcategory;
SELECT * FROM analytics.v_annual_te_breakdown;
SELECT * FROM analytics.v_annual_vendor_dashboard LIMIT 25;
SELECT * FROM analytics.v_annual_cost_per_employee;
SELECT * FROM analytics.v_exec_qa_checks_2025;



-- Query 1: Monthly commission for Sample Employee
-- Purpose:
-- Shows month-by-month commission earnings for a specific employee.
-- Good for explaining trends, seasonality, and individual performance over time.
-- Query 1: Monthly commission for Sample Employee
-- Purpose:
-- Shows month-by-month commission totals for one employee.
-- Query 2: Total annual commission for Sample Employee
-- Purpose:
-- Shows full-year commission total for one employee.

SELECT
    employee_name_clean,
    ROUND(SUM(commission_amount), 2) AS total_commission_2025
FROM analytics.commission_2025_clean
WHERE employee_name_clean ILIKE '%sample employee%'
GROUP BY employee_name_clean;




-- Query 5: Payroll by team
-- Purpose:
-- Summarizes headcount and total base salary by team.

SELECT
    team,
    COUNT(*) AS headcount,
    ROUND(SUM(base_salary_annual), 2) AS total_base_salary
FROM analytics.budget_master_clean
GROUP BY team
ORDER BY total_base_salary DESC;



-- Query 6: Full employee comp view
-- Purpose:
-- Shows salary + commission for one employee in one clean view.

-- Query 7: Monthly commission summary view for a sample employee
-- Purpose:
-- Pulls the selected employee's monthly commission from the prebuilt summary view.

-- Query 8: Monthly commission summary for the whole company
-- Purpose:
-- Uses the summary view to show monthly commission totals across all employees.
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'analytics'
  AND table_name = 'te_2025_clean'
ORDER BY ordinal_position;