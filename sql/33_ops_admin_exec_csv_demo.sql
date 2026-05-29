-- QUERY 1
-- What this shows:
-- This gives the number of people in Ops/Admin/Exec
-- and the total salary actually expected to be paid in 2026.

SELECT
    COUNT(*) AS headcount_ops_admin_exec,
    ROUND(SUM(total_salary_paid), 2) AS total_salary_paid_2026
FROM analytics.ops_admin_exec_personnel_2026_clean; 


-- QUERY 2
-- What this shows:
-- This expands beyond salary and shows the true annual cost of the team,
-- including benefits, software, and T&E.

SELECT
    COUNT(*) AS headcount,
    ROUND(SUM(total_salary_paid), 2) AS total_salary_paid,
    ROUND(SUM(COALESCE(annual_benefits_cost, 0)), 2) AS total_benefits,
    ROUND(SUM(COALESCE(annual_sw_exp, 0)), 2) AS total_software_cost,
    ROUND(SUM(COALESCE(annual_te, 0)), 2) AS total_te,
    ROUND(SUM(COALESCE(total_cost, 0)), 2) AS total_team_cost
FROM analytics.ops_admin_exec_personnel_2026_clean;


-- QUERY 3
-- What this shows:
-- This shows how the team’s costs are spread across the year month by month,
-- which helps explain burn and cash flow.

SELECT
    ROUND(SUM(COALESCE(january, 0)), 2) AS jan,
    ROUND(SUM(COALESCE(february, 0)), 2) AS feb,
    ROUND(SUM(COALESCE(march, 0)), 2) AS mar,
    ROUND(SUM(COALESCE(april, 0)), 2) AS apr,
    ROUND(SUM(COALESCE(may, 0)), 2) AS may,
    ROUND(SUM(COALESCE(june, 0)), 2) AS jun,
    ROUND(SUM(COALESCE(july, 0)), 2) AS jul,
    ROUND(SUM(COALESCE(august, 0)), 2) AS aug,
    ROUND(SUM(COALESCE(september, 0)), 2) AS sep,
    ROUND(SUM(COALESCE(october, 0)), 2) AS oct,
    ROUND(SUM(COALESCE(november, 0)), 2) AS nov,
    ROUND(SUM(COALESCE(december, 0)), 2) AS dec
FROM analytics.ops_admin_exec_personnel_2026_clean;




-- =========================================================
-- RESET THE CLEAN TABLE
-- =========================================================

DROP TABLE IF EXISTS analytics.ops_admin_exec_personnel_2026_clean;

CREATE TABLE analytics.ops_admin_exec_personnel_2026_clean AS
SELECT
    TRIM(first_name_text) AS first_name,
    TRIM(last_name_text) AS last_name,
    TRIM(full_name_text) AS full_name,
    TRIM(email_address_text) AS email_address,
    TRIM(location_text) AS location,
    TRIM(team_text) AS team,
    TRIM(employee_type_text) AS employee_type,

    CASE
        WHEN TRIM(total_monthly_salaries_text) IN ('', '$ -', '$ -   ', '-') THEN NULL
        ELSE NULLIF(REGEXP_REPLACE(total_monthly_salaries_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC
    END AS total_monthly_salaries,

    CASE
        WHEN TRIM(total_annual_salaries_theoretical_text) IN ('', '$ -', '$ -   ', '-') THEN NULL
        ELSE NULLIF(REGEXP_REPLACE(total_annual_salaries_theoretical_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC
    END AS total_annual_salaries_theoretical,

    CASE
        WHEN TRIM(total_salary_paid_text) IN ('', '$ -', '$ -   ', '-') THEN NULL
        ELSE NULLIF(REGEXP_REPLACE(total_salary_paid_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC
    END AS total_salary_paid,

    TRIM(uses_woo_benefits_text) AS uses_woo_benefits,

    CASE
        WHEN TRIM(benefits_multiplier_text) IN ('', '$ -', '$ -   ', '-') THEN NULL
        ELSE NULLIF(REGEXP_REPLACE(benefits_multiplier_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC
    END AS benefits_multiplier,

    CASE
        WHEN TRIM(annual_benefits_cost_text) IN ('', '$ -', '$ -   ', '-') THEN NULL
        ELSE NULLIF(REGEXP_REPLACE(annual_benefits_cost_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC
    END AS annual_benefits_cost,

    CASE
        WHEN TRIM(annual_bonus_text) IN ('', '$ -', '$ -   ', '-') THEN NULL
        ELSE NULLIF(REGEXP_REPLACE(annual_bonus_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC
    END AS annual_bonus,

    CASE
        WHEN TRIM(annual_sw_exp_text) IN ('', '$ -', '$ -   ', '-') THEN NULL
        ELSE NULLIF(REGEXP_REPLACE(annual_sw_exp_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC
    END AS annual_sw_exp,

    CASE
        WHEN TRIM(annual_te_text) IN ('', '$ -', '$ -   ', '-') THEN NULL
        ELSE NULLIF(REGEXP_REPLACE(annual_te_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC
    END AS annual_te,

    CASE
        WHEN TRIM(total_text) IN ('', '$ -', '$ -   ', '-') THEN NULL
        ELSE NULLIF(REGEXP_REPLACE(total_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC
    END AS total_cost,

    TRIM(title_text) AS title,
    TRIM(level_text) AS level_name,

    CASE
        WHEN TRIM(start_date_text) = '' THEN NULL
        ELSE TO_DATE(TRIM(start_date_text), 'MM/DD/YYYY')
    END AS start_date,

    CASE
        WHEN TRIM(end_date_text) = '' THEN NULL
        ELSE TO_DATE(TRIM(end_date_text), 'MM/DD/YYYY')
    END AS end_date,

    TRIM(bonus_match_name_text) AS bonus_match_name,

    CASE
        WHEN TRIM(no_of_months_text) IN ('', '$ -', '$ -   ', '-') THEN NULL
        ELSE NULLIF(REGEXP_REPLACE(no_of_months_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC
    END AS no_of_months,

    CASE WHEN TRIM(january_text)   IN ('', '$ -', '$ -   ', '-') THEN NULL ELSE NULLIF(REGEXP_REPLACE(january_text,   '[^0-9.\-]', '', 'g'), '')::NUMERIC END AS january,
    CASE WHEN TRIM(february_text)  IN ('', '$ -', '$ -   ', '-') THEN NULL ELSE NULLIF(REGEXP_REPLACE(february_text,  '[^0-9.\-]', '', 'g'), '')::NUMERIC END AS february,
    CASE WHEN TRIM(march_text)     IN ('', '$ -', '$ -   ', '-') THEN NULL ELSE NULLIF(REGEXP_REPLACE(march_text,     '[^0-9.\-]', '', 'g'), '')::NUMERIC END AS march,
    CASE WHEN TRIM(april_text)     IN ('', '$ -', '$ -   ', '-') THEN NULL ELSE NULLIF(REGEXP_REPLACE(april_text,     '[^0-9.\-]', '', 'g'), '')::NUMERIC END AS april,
    CASE WHEN TRIM(may_text)       IN ('', '$ -', '$ -   ', '-') THEN NULL ELSE NULLIF(REGEXP_REPLACE(may_text,       '[^0-9.\-]', '', 'g'), '')::NUMERIC END AS may,
    CASE WHEN TRIM(june_text)      IN ('', '$ -', '$ -   ', '-') THEN NULL ELSE NULLIF(REGEXP_REPLACE(june_text,      '[^0-9.\-]', '', 'g'), '')::NUMERIC END AS june,
    CASE WHEN TRIM(july_text)      IN ('', '$ -', '$ -   ', '-') THEN NULL ELSE NULLIF(REGEXP_REPLACE(july_text,      '[^0-9.\-]', '', 'g'), '')::NUMERIC END AS july,
    CASE WHEN TRIM(august_text)    IN ('', '$ -', '$ -   ', '-') THEN NULL ELSE NULLIF(REGEXP_REPLACE(august_text,    '[^0-9.\-]', '', 'g'), '')::NUMERIC END AS august,
    CASE WHEN TRIM(september_text) IN ('', '$ -', '$ -   ', '-') THEN NULL ELSE NULLIF(REGEXP_REPLACE(september_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC END AS september,
    CASE WHEN TRIM(october_text)   IN ('', '$ -', '$ -   ', '-') THEN NULL ELSE NULLIF(REGEXP_REPLACE(october_text,   '[^0-9.\-]', '', 'g'), '')::NUMERIC END AS october,
    CASE WHEN TRIM(november_text)  IN ('', '$ -', '$ -   ', '-') THEN NULL ELSE NULLIF(REGEXP_REPLACE(november_text,  '[^0-9.\-]', '', 'g'), '')::NUMERIC END AS november,
    CASE WHEN TRIM(december_text)  IN ('', '$ -', '$ -   ', '-') THEN NULL ELSE NULLIF(REGEXP_REPLACE(december_text,  '[^0-9.\-]', '', 'g'), '')::NUMERIC END AS december,

    NOW() AS loaded_at
FROM raw.ops_admin_exec_personnel_2026
WHERE TRIM(first_name_text) <> ''
  AND TRIM(team_text) = 'Ops/Admin/Exec'
  AND POSITION('@' IN TRIM(email_address_text)) > 0;





SELECT COUNT(*) AS row_count
FROM analytics.ops_admin_exec_personnel_2026_clean;


SELECT first_name, last_name, email_address, team, total_salary_paid
FROM analytics.ops_admin_exec_personnel_2026_clean
ORDER BY first_name;


-- 1) Does the raw table exist?
SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_schema = 'raw'
  AND table_name = 'ops_admin_exec_personnel_2026';


-- 2) How many rows are in the raw table?
SELECT COUNT(*) AS raw_row_count
FROM raw.ops_admin_exec_personnel_2026;


-- 3) Show me the first 10 raw rows
SELECT *
FROM raw.ops_admin_exec_personnel_2026
LIMIT 10;



COPY raw.ops_admin_exec_personnel_2026
FROM '/path/to/data/2026_OpsAdminExec_Personnel.csv'
WITH (
    FORMAT csv,
    HEADER true
);


SELECT COUNT(*) AS raw_row_count
FROM raw.ops_admin_exec_personnel_2026;


SELECT *
FROM raw.ops_admin_exec_personnel_2026
LIMIT 10;






