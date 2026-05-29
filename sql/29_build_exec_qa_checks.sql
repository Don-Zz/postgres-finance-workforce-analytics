-- =========================================================
-- 29_build_exec_qa_checks.sql
-- Executive QA checks for unified 2025 cost model
-- =========================================================

DROP VIEW IF EXISTS analytics.v_exec_qa_checks_2025;

CREATE VIEW analytics.v_exec_qa_checks_2025 AS

WITH payroll_source AS (
    SELECT
        'Payroll' AS cost_category,
        ROUND(SUM(payroll_total_monthly), 2) AS source_total
    FROM analytics.payroll_cost_2025_monthly
),

payroll_fact AS (
    SELECT
        'Payroll' AS cost_category,
        ROUND(SUM(amount), 2) AS fact_total
    FROM analytics.fact_cost_monthly_2025
    WHERE cost_category = 'Payroll'
),

vendors_source AS (
    SELECT
        'Vendors' AS cost_category,
        ROUND(SUM(vendors_total_monthly), 2) AS source_total
    FROM analytics.vendors_cost_2025_monthly
),

vendors_fact AS (
    SELECT
        'Vendors' AS cost_category,
        ROUND(SUM(amount), 2) AS fact_total
    FROM analytics.fact_cost_monthly_2025
    WHERE cost_category = 'Vendors'
),

commissions_source AS (
    SELECT
        'Commissions' AS cost_category,
        ROUND(SUM(commission_total_monthly), 2) AS source_total
    FROM analytics.commission_cost_2025_monthly
),

commissions_fact AS (
    SELECT
        'Commissions' AS cost_category,
        ROUND(SUM(amount), 2) AS fact_total
    FROM analytics.fact_cost_monthly_2025
    WHERE cost_category = 'Commissions'
),

te_source AS (
    SELECT
        'T&E' AS cost_category,
        ROUND(SUM(amount), 2) AS source_total
    FROM analytics.te_cost_2025_monthly
),

te_fact AS (
    SELECT
        'T&E' AS cost_category,
        ROUND(SUM(amount), 2) AS fact_total
    FROM analytics.fact_cost_monthly_2025
    WHERE cost_category = 'T&E'
),

combined AS (
    SELECT
        s.cost_category,
        s.source_total,
        f.fact_total
    FROM payroll_source s
    JOIN payroll_fact f USING (cost_category)

    UNION ALL

    SELECT
        s.cost_category,
        s.source_total,
        f.fact_total
    FROM vendors_source s
    JOIN vendors_fact f USING (cost_category)

    UNION ALL

    SELECT
        s.cost_category,
        s.source_total,
        f.fact_total
    FROM commissions_source s
    JOIN commissions_fact f USING (cost_category)

    UNION ALL

    SELECT
        s.cost_category,
        s.source_total,
        f.fact_total
    FROM te_source s
    JOIN te_fact f USING (cost_category)
)

SELECT
    cost_category,
    source_total,
    fact_total,
    ROUND(fact_total - source_total, 2) AS variance,
    CASE
        WHEN ROUND(fact_total - source_total, 2) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS qa_status
FROM combined
ORDER BY cost_category;



-- Executive QA Checks
SELECT *
FROM analytics.v_exec_qa_checks_2025;



-- 2. T&E QA
SELECT
    ROUND(SUM(amount), 2) AS te_fact_total
FROM analytics.fact_cost_monthly_2025
WHERE cost_category = 'T&E';