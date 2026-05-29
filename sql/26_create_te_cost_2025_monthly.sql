DROP VIEW IF EXISTS analytics.te_cost_2025_monthly;

CREATE VIEW analytics.te_cost_2025_monthly AS
SELECT
    month_date,
    cost_category,
    leadership_category AS cost_subcategory,
    SUM(amount) AS amount
FROM analytics.te_2025_clean
GROUP BY month_date, cost_category, leadership_category
ORDER BY month_date, cost_category, leadership_category;


-- testing
SELECT *
FROM analytics.te_cost_2025_monthly;


