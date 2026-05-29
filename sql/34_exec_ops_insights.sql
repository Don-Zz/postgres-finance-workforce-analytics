-- =========================================================
-- 34_exec_ops_insights.sql
-- Purpose:
-- Leadership-facing queries for the Ops/Admin/Exec 2026 budget model.
-- These queries answer practical questions about headcount, workforce mix,
-- attrition, payroll structure, T&E overhead, and the size of Ops relative
-- to the broader company.
--
-- Data source:
-- analytics.ops_admin_exec_personnel_2026_typed
--
-- Note:
-- employee_id is based on email_address and serves as the unique employee key.
-- =========================================================



-- =========================================================
-- QUERY 1: Current Planned Ops/Admin/Exec Headcount
-- =========================================================
-- What this shows:
-- Counts the number of employees in the Ops/Admin/Exec planning file
-- who have salary planned to be paid in 2026.
--
-- Why this matters:
-- This is the effective active planned workforce for the team.

SELECT
    COUNT(*) AS active_planned_headcount
FROM analytics.ops_admin_exec_personnel_2026_typed
WHERE COALESCE(total_salary_paid, 0) > 0;



-- =========================================================
-- QUERY 2: Workforce Mix by Employment Type
-- =========================================================
-- What this shows:
-- Breaks down the team into FTE, Contractors, and Internal Contractors.
--
-- Why this matters:
-- Helps leadership understand workforce structure and staffing flexibility.

SELECT
    employee_type,
    COUNT(*) AS headcount
FROM analytics.ops_admin_exec_personnel_2026_typed
GROUP BY employee_type
ORDER BY headcount DESC;



-- =========================================================
-- QUERY 3: Employees Leaving in 2026
-- =========================================================
-- What this shows:
-- Counts employees with an end date in calendar year 2026
-- and sums the salary attached to those employees.
--
-- Why this matters:
-- Gives a direct view into attrition or planned departures
-- and the payroll impact associated with them.

SELECT
    COUNT(*) AS employees_leaving_in_2026,
    ROUND(SUM(COALESCE(total_salary_paid, 0)), 2) AS salary_paid_for_leavers
FROM analytics.ops_admin_exec_personnel_2026_typed
WHERE end_date >= DATE '2026-01-01'
  AND end_date <= DATE '2026-12-31';



-- =========================================================
-- QUERY 4: Shortest-Tenured Employee
-- =========================================================
-- What this shows:
-- Finds the employee with the shortest duration between start and end date.
--
-- Why this matters:
-- Highlights very short-tenure cases, which may point to churn,
-- temporary staffing, or unusual hiring patterns.

SELECT
    employee_id,
    first_name,
    last_name,
    start_date,
    end_date,
    (end_date - start_date) AS tenure_days
FROM analytics.ops_admin_exec_personnel_2026_typed
WHERE start_date IS NOT NULL
  AND end_date IS NOT NULL
  AND end_date >= start_date
ORDER BY tenure_days ASC
LIMIT 1;



-- =========================================================
-- QUERY 5: T&E Overhead Per Employee
-- =========================================================
-- What this shows:
-- Calculates total annual T&E, average annual T&E per employee,
-- and average monthly T&E per employee.
--
-- Why this matters:
-- Moves the conversation beyond salaries and shows employee overhead burden.

SELECT
    COUNT(*) AS headcount,
    ROUND(SUM(COALESCE(annual_te, 0)), 2) AS total_annual_te,
    ROUND(AVG(COALESCE(annual_te, 0)), 2) AS avg_annual_te_per_employee,
    ROUND(AVG(COALESCE(annual_te, 0)) / 12.0, 2) AS avg_monthly_te_per_employee
FROM analytics.ops_admin_exec_personnel_2026_typed;



-- =========================================================
-- QUERY 6: Ops Headcount as % of Total Company Headcount
-- =========================================================
-- What this shows:
-- Compares Ops/Admin/Exec headcount against total company headcount
-- from the broader company payroll table.
--
-- Why this matters:
-- Shows the relative size of Ops/Admin/Exec within the company.

WITH ops AS (
    SELECT COUNT(*) AS ops_headcount
    FROM analytics.ops_admin_exec_personnel_2026_typed
),
company AS (
    SELECT COUNT(*) AS company_headcount
    FROM analytics.budget_master_clean
)
SELECT
    ops.ops_headcount,
    company.company_headcount,
    ROUND(
        ops.ops_headcount::numeric
        / NULLIF(company.company_headcount, 0) * 100,
        2
    ) AS ops_pct_of_company
FROM ops
CROSS JOIN company;


-- =========================================================
-- QUERY 7: Total Company Software Spend in 2025 and Ops Share
-- =========================================================
-- What this shows:
-- This query compares total company software spend in 2025
-- against the Ops/Admin/Exec software share from the Ops budget model.
--
-- Why this matters:
-- It shows how much of the company’s software burden is being carried
-- by the Ops/Admin/Exec team, both in dollars and as a percentage.
--
-- Note:
-- Company total comes from the 2025 vendor/software table.
-- Ops share comes from the Ops/Admin/Exec employee-level budget model.

WITH company_sw AS (
    SELECT
        SUM(total_spend_2025) AS total_company_sw_2025
    FROM analytics.vendors_2025_clean
),
ops_sw AS (
    SELECT
        SUM(COALESCE(annual_sw_exp, 0)) AS total_ops_sw
    FROM analytics.ops_admin_exec_personnel_2026_typed
)
SELECT
    ROUND(company_sw.total_company_sw_2025, 2) AS total_company_sw_2025,
    ROUND(ops_sw.total_ops_sw, 2) AS total_ops_sw_share,
    ROUND(
        ops_sw.total_ops_sw
        / NULLIF(company_sw.total_company_sw_2025, 0) * 100,
        2
    ) AS ops_pct_of_company_sw
FROM company_sw
CROSS JOIN ops_sw;