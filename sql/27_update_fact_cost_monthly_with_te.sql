CREATE VIEW analytics.fact_cost_monthly_2025 AS

-- Payroll: Salary
SELECT
    month_date,
    'Payroll' AS cost_category,
    'Salary' AS cost_subcategory,
    payroll_salary_monthly AS amount
FROM analytics.payroll_cost_2025_monthly

UNION ALL

-- Payroll: Benefits
SELECT
    month_date,
    'Payroll' AS cost_category,
    'Benefits' AS cost_subcategory,
    payroll_benefits_monthly AS amount
FROM analytics.payroll_cost_2025_monthly

UNION ALL

-- Vendors (Software / Tools)
SELECT
    month_date,
    'Vendors' AS cost_category,
    'Software / Vendors' AS cost_subcategory,
    vendors_total_monthly AS amount
FROM analytics.vendors_cost_2025_monthly

UNION ALL

-- Commissions
SELECT
    month_date,
    'Commissions' AS cost_category,
    'Sales Commissions' AS cost_subcategory,
    commission_total_monthly AS amount
FROM analytics.commission_cost_2025_monthly

UNION ALL

-- T&E (already granular)
SELECT
    month_date,
    cost_category,
    cost_subcategory,
    amount
FROM analytics.te_cost_2025_monthly;




-- Full view
SELECT *
FROM analytics.fact_cost_monthly_2025
ORDER BY month_date, cost_category;


--2. Totals by category (sanity check)
SELECT
    cost_category,
    ROUND(SUM(amount), 2) AS total
FROM analytics.fact_cost_monthly_2025
GROUP BY cost_category
ORDER BY total DESC;


--3. Payroll check (this is the trap most people screw up)
SELECT
    month_date,
    ROUND(SUM(amount), 2) AS payroll_fact_total
FROM analytics.fact_cost_monthly_2025
WHERE cost_category = 'Payroll'
GROUP BY month_date
ORDER BY month_date;

-- Compare with:

SELECT
    month_date,
    ROUND(payroll_total_monthly, 2) AS payroll_source
FROM analytics.payroll_cost_2025_monthly
ORDER BY month_date;