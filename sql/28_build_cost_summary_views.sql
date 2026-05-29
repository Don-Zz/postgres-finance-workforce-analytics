-- 1) Monthly total burn
DROP VIEW IF EXISTS analytics.v_monthly_total_burn_2025;

CREATE VIEW analytics.v_monthly_total_burn_2025 AS
SELECT
    month_date,
    ROUND(SUM(amount), 2) AS total_burn
FROM analytics.fact_cost_monthly_2025
GROUP BY month_date
ORDER BY month_date;


-- 2) Monthly burn by category
DROP VIEW IF EXISTS analytics.v_monthly_burn_by_category_2025;

CREATE VIEW analytics.v_monthly_burn_by_category_2025 AS
SELECT
    month_date,
    cost_category,
    ROUND(SUM(amount), 2) AS total_amount
FROM analytics.fact_cost_monthly_2025
GROUP BY month_date, cost_category
ORDER BY month_date, cost_category;


-- 3) Monthly burn by category + subcategory
DROP VIEW IF EXISTS analytics.v_monthly_burn_by_subcategory_2025;

CREATE VIEW analytics.v_monthly_burn_by_subcategory_2025 AS
SELECT
    month_date,
    cost_category,
    cost_subcategory,
    ROUND(SUM(amount), 2) AS total_amount
FROM analytics.fact_cost_monthly_2025
GROUP BY month_date, cost_category, cost_subcategory
ORDER BY month_date, cost_category, cost_subcategory;


-- 4) Category share of monthly burn
DROP VIEW IF EXISTS analytics.v_monthly_category_share_2025;

CREATE VIEW analytics.v_monthly_category_share_2025 AS
WITH monthly_category AS (
    SELECT
        month_date,
        cost_category,
        SUM(amount) AS category_amount
    FROM analytics.fact_cost_monthly_2025
    GROUP BY month_date, cost_category
),
monthly_total AS (
    SELECT
        month_date,
        SUM(amount) AS total_burn
    FROM analytics.fact_cost_monthly_2025
    GROUP BY month_date
)
SELECT
    c.month_date,
    c.cost_category,
    ROUND(c.category_amount, 2) AS category_amount,
    ROUND(t.total_burn, 2) AS total_burn,
    ROUND(
        CASE
            WHEN t.total_burn = 0 THEN 0
            ELSE (c.category_amount / t.total_burn) * 100
        END,
        2
    ) AS pct_of_month
FROM monthly_category c
JOIN monthly_total t
  ON c.month_date = t.month_date
ORDER BY c.month_date, c.cost_category;


-- 5) Month-over-month burn change
DROP VIEW IF EXISTS analytics.v_monthly_burn_mom_2025;

CREATE VIEW analytics.v_monthly_burn_mom_2025 AS
WITH monthly AS (
    SELECT
        month_date,
        SUM(amount) AS total_burn
    FROM analytics.fact_cost_monthly_2025
    GROUP BY month_date
)
SELECT
    month_date,
    ROUND(total_burn, 2) AS total_burn,
    ROUND(LAG(total_burn) OVER (ORDER BY month_date), 2) AS prior_month_burn,
    ROUND(
        total_burn - LAG(total_burn) OVER (ORDER BY month_date),
        2
    ) AS mom_change_amount,
    ROUND(
        CASE
            WHEN LAG(total_burn) OVER (ORDER BY month_date) IS NULL THEN NULL
            WHEN LAG(total_burn) OVER (ORDER BY month_date) = 0 THEN NULL
            ELSE (
                (total_burn - LAG(total_burn) OVER (ORDER BY month_date))
                / LAG(total_burn) OVER (ORDER BY month_date)
            ) * 100
        END,
        2
    ) AS mom_change_pct
FROM monthly
ORDER BY month_date;


-- 6) Cumulative burn through the year
DROP VIEW IF EXISTS analytics.v_cumulative_burn_2025;

CREATE VIEW analytics.v_cumulative_burn_2025 AS
WITH monthly AS (
    SELECT
        month_date,
        SUM(amount) AS total_burn
    FROM analytics.fact_cost_monthly_2025
    GROUP BY month_date
)
SELECT
    month_date,
    ROUND(total_burn, 2) AS total_burn,
    ROUND(
        SUM(total_burn) OVER (
            ORDER BY month_date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
        2
    ) AS cumulative_burn
FROM monthly
ORDER BY month_date;


-- 7) Annual total by category
DROP VIEW IF EXISTS analytics.v_annual_cost_by_category_2025;

CREATE VIEW analytics.v_annual_cost_by_category_2025 AS
SELECT
    cost_category,
    ROUND(SUM(amount), 2) AS total_amount
FROM analytics.fact_cost_monthly_2025
GROUP BY cost_category
ORDER BY total_amount DESC;


-- 8) Annual total by subcategory
DROP VIEW IF EXISTS analytics.v_annual_cost_by_subcategory_2025;

CREATE VIEW analytics.v_annual_cost_by_subcategory_2025 AS
SELECT
    cost_category,
    cost_subcategory,
    ROUND(SUM(amount), 2) AS total_amount
FROM analytics.fact_cost_monthly_2025
GROUP BY cost_category, cost_subcategory
ORDER BY total_amount DESC;



----
-- Monthly total burn
SELECT *
FROM analytics.v_monthly_total_burn_2025;

-- Monthly burn by category
SELECT *
FROM analytics.v_monthly_burn_by_category_2025
ORDER BY month_date, total_amount DESC;

--Category share
SELECT *
FROM analytics.v_monthly_category_share_2025
ORDER BY month_date, pct_of_month DESC;

--MoM burn change
SELECT *
FROM analytics.v_monthly_burn_mom_2025;

--Cumulative burn
SELECT *
FROM analytics.v_cumulative_burn_2025;

--Annual category totals
SELECT *
FROM analytics.v_annual_cost_by_category_2025;