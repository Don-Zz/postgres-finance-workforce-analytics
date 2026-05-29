-- Query 1: Total commissions paid to Sales
-- Purpose:
-- Shows total 2025 commissions for employees mapped to the Sales team.

SELECT
    team,
    ROUND(SUM(commission_amount), 2) AS total_commissions_2025
FROM analytics.commission_2025_joined_payroll
WHERE team ILIKE '%sales%'
GROUP BY team
ORDER BY total_commissions_2025 DESC;



-- Query 2: Monthly commissions for Sales
-- Purpose:
-- Shows how Sales commission expense changes month by month.

SELECT
    DATE_TRUNC('month', commission_month_date)::date AS month,
    ROUND(SUM(commission_amount), 2) AS sales_commissions
FROM analytics.commission_2025_joined_payroll
WHERE team ILIKE '%sales%'
GROUP BY DATE_TRUNC('month', commission_month_date)
ORDER BY month;


-- Query 3: Total payroll for Ops
-- Purpose:
-- Shows total annual payroll for employees in Operations.

SELECT
    team,
    COUNT(*) AS headcount,
    ROUND(SUM(base_salary_annual), 2) AS total_payroll_annual
FROM analytics.budget_master_clean
WHERE team ILIKE '%ops%'
   OR team ILIKE '%operations%'
GROUP BY team
ORDER BY total_payroll_annual DESC;


-- Query 4: Total payroll by team
-- Purpose:
-- Executive view of payroll cost by department/team.

SELECT
    team,
    COUNT(*) AS headcount,
    ROUND(SUM(base_salary_annual), 2) AS total_payroll_annual
FROM analytics.budget_master_clean
GROUP BY team
ORDER BY total_payroll_annual DESC;


-- Query 1: Total projected software spend for 2026
-- Purpose:
-- Uses 2025 average monthly spend as the baseline and annualizes it for 2026.

SELECT
    ROUND(SUM(avg_monthly_spend_2025), 2) AS projected_monthly_sw_2026,
    ROUND(SUM(avg_monthly_spend_2025) * 12, 2) AS projected_annual_sw_2026
FROM analytics.vendors_2025_clean;





-- Total payroll + headcount for Ops / Exec
-- Purpose:
-- Shows how many employees are in Ops/Exec
-- and the total annual salaries paid (or planned)

-- Ops/Admin/Exec headcount + full-year theoretical + projected 2026 salary paid
-- Purpose:
-- Matches the budget-sheet style logic by prorating salary based on months active in 2026.

-- Projected 2026 salary paid for Ops/Admin/Exec only

WITH scoped AS (
    SELECT
        employee_id,
        base_salary_annual,
        start_date,
        COALESCE(end_date, DATE '2026-12-31') AS end_date
    FROM analytics.budget_master_clean
    WHERE team = 'Ops/Admin/Exec'
),
active_2026 AS (
    SELECT
        employee_id,
        base_salary_annual,
        GREATEST(start_date, DATE '2026-01-01') AS active_start,
        LEAST(end_date, DATE '2026-12-31') AS active_end
    FROM scoped
)
SELECT
    COUNT(*) AS headcount,
    ROUND(SUM(
        CASE
            WHEN active_start > active_end THEN 0
            ELSE (base_salary_annual / 12.0) * (
                (
                    EXTRACT(YEAR FROM active_end) * 12 + EXTRACT(MONTH FROM active_end)
                ) - (
                    EXTRACT(YEAR FROM active_start) * 12 + EXTRACT(MONTH FROM active_start)
                ) + 1
            )
        END
    ), 2) AS projected_salary_paid_2026
FROM active_2026;