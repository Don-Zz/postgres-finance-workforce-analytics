-- =========================================================
-- 30_build_exec_dashboard_queries.sql
-- Executive-ready dashboard views
-- =========================================================


-- =========================================================
-- A) Monthly total spend
-- =========================================================

DROP VIEW IF EXISTS analytics.v_monthly_total_spend;

CREATE VIEW analytics.v_monthly_total_spend AS
WITH monthly_base AS (
    SELECT
        month_date,
        cost_category,
        SUM(amount) AS amount
    FROM analytics.fact_cost_monthly_2025
    GROUP BY month_date, cost_category
)
SELECT
    month_date,
    ROUND(SUM(amount), 2) AS total_spend,
    ROUND(SUM(CASE WHEN cost_category = 'Payroll' THEN amount ELSE 0 END), 2) AS payroll_spend,
    ROUND(SUM(CASE WHEN cost_category = 'Vendors' THEN amount ELSE 0 END), 2) AS vendor_spend,
    ROUND(SUM(CASE WHEN cost_category = 'Commissions' THEN amount ELSE 0 END), 2) AS commission_spend,
    ROUND(SUM(CASE WHEN cost_category = 'T&E' THEN amount ELSE 0 END), 2) AS te_spend
FROM monthly_base
GROUP BY month_date
ORDER BY month_date;


-- =========================================================
-- B) Vendor dashboard view
-- Safe version with current columns only
-- =========================================================

DROP VIEW IF EXISTS analytics.v_vendor_dashboard;

CREATE VIEW analytics.v_vendor_dashboard AS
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



SELECT *
FROM analytics.v_monthly_total_spend;