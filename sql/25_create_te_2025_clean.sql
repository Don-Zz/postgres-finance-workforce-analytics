DROP TABLE IF EXISTS analytics.te_2025_clean;

CREATE TABLE analytics.te_2025_clean AS
SELECT
    CAST(year AS INT) AS year,
    CAST(month_date AS DATE) AS month_date,
    TRIM(category) AS category,
    TRIM(subcategory) AS subcategory,
    CAST(
        NULLIF(REGEXP_REPLACE(amount, '[^0-9.\-]', '', 'g'), '')
        AS NUMERIC(12,2)
    ) AS amount,
    TRIM(cost_category) AS cost_category,
    TRIM(leadership_category) AS leadership_category,
    TRIM(distribution_account_raw) AS distribution_account_raw
FROM raw.te_2025;


--Verify the cleaned data
SELECT *
FROM analytics.te_2025_clean;


SELECT SUM(amount) AS total_te_2025
FROM analytics.te_2025_clean;