-- =====================================================
-- Step 1: Create raw table for Ops/Admin/Exec CSV
-- =====================================================

DROP TABLE IF EXISTS raw.ops_admin_exec_personnel_2026;

CREATE TABLE raw.ops_admin_exec_personnel_2026 (
    location_text TEXT,
    team_text TEXT,
    employee_type_text TEXT,
    total_monthly_salaries_text TEXT,
    total_annual_salaries_theoretical_text TEXT,
    total_salary_paid_text TEXT,
    uses_woo_benefits_text TEXT,
    benefits_multiplier_text TEXT,
    annual_benefits_cost_text TEXT,
    annual_bonus_text TEXT,
    annual_sw_exp_text TEXT,
    annual_te_text TEXT,
    total_text TEXT,
    title_text TEXT
);


DROP TABLE IF EXISTS raw.temp_csv_probe;

CREATE TABLE raw.temp_csv_probe (
    col1 TEXT,
    col2 TEXT,
    col3 TEXT,
    col4 TEXT,
    col5 TEXT,
    col6 TEXT,
    col7 TEXT,
    col8 TEXT,
    col9 TEXT,
    col10 TEXT,
    col11 TEXT,
    col12 TEXT,
    col13 TEXT,
    col14 TEXT,
    col15 TEXT,
    col16 TEXT,
    col17 TEXT,
    col18 TEXT,
    col19 TEXT,
    col20 TEXT,
    col21 TEXT,
    col22 TEXT,
    col23 TEXT,
    col24 TEXT,
    col25 TEXT,
    col26 TEXT,
    col27 TEXT,
    col28 TEXT,
    col29 TEXT,
    col30 TEXT,
    col31 TEXT,
    col32 TEXT,
    col33 TEXT,
    col34 TEXT,
    col35 TEXT
);







DROP TABLE IF EXISTS raw.ops_admin_exec_personnel_2026;

CREATE TABLE raw.ops_admin_exec_personnel_2026 (
    first_name_text TEXT,
    last_name_text TEXT,
    full_name_text TEXT,
    email_address_text TEXT,
    location_text TEXT,
    team_text TEXT,
    employee_type_text TEXT,
    total_monthly_salaries_text TEXT,
    total_annual_salaries_theoretical_text TEXT,
    total_salary_paid_text TEXT,
    uses_woo_benefits_text TEXT,
    benefits_multiplier_text TEXT,
    annual_benefits_cost_text TEXT,
    annual_bonus_text TEXT,
    annual_sw_exp_text TEXT,
    annual_te_text TEXT,
    total_text TEXT,
    title_text TEXT,
    level_text TEXT,
    start_date_text TEXT,
    end_date_text TEXT,
    bonus_match_name_text TEXT,
    no_of_months_text TEXT,
    january_text TEXT,
    february_text TEXT,
    march_text TEXT,
    april_text TEXT,
    may_text TEXT,
    june_text TEXT,
    july_text TEXT,
    august_text TEXT,
    september_text TEXT,
    october_text TEXT,
    november_text TEXT,
    december_text TEXT,
    extra_text TEXT
);


COPY raw.ops_admin_exec_personnel_2026
FROM '/path/to/data/2026_OpsAdminExec_Personnel.csv'
WITH (
    FORMAT csv,
    HEADER true
);


SELECT COUNT(*) AS row_count
FROM raw.ops_admin_exec_personnel_2026;


SELECT *
FROM raw.ops_admin_exec_personnel_2026
LIMIT 11;


DROP TABLE IF EXISTS analytics.ops_admin_exec_personnel_2026_clean;

CREATE TABLE analytics.ops_admin_exec_personnel_2026_clean AS
SELECT
    NULLIF(TRIM(first_name_text), '') AS first_name,
    NULLIF(TRIM(last_name_text), '') AS last_name,
    NULLIF(TRIM(full_name_text), '') AS full_name,
    NULLIF(TRIM(email_address_text), '') AS email_address,
    NULLIF(TRIM(location_text), '') AS location,
    NULLIF(TRIM(team_text), '') AS team,
    NULLIF(TRIM(employee_type_text), '') AS employee_type,
    NULLIF(REGEXP_REPLACE(total_monthly_salaries_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS total_monthly_salaries,
    NULLIF(REGEXP_REPLACE(total_annual_salaries_theoretical_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS total_annual_salaries_theoretical,
    NULLIF(REGEXP_REPLACE(total_salary_paid_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS total_salary_paid,
    NULLIF(TRIM(uses_woo_benefits_text), '') AS uses_woo_benefits,
    NULLIF(REGEXP_REPLACE(benefits_multiplier_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS benefits_multiplier,
    NULLIF(REGEXP_REPLACE(annual_benefits_cost_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS annual_benefits_cost,
    NULLIF(REGEXP_REPLACE(annual_bonus_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS annual_bonus,
    NULLIF(REGEXP_REPLACE(annual_sw_exp_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS annual_sw_exp,
    NULLIF(REGEXP_REPLACE(annual_te_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS annual_te,
    NULLIF(REGEXP_REPLACE(total_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS total_cost,
    NULLIF(TRIM(title_text), '') AS title,
    NULLIF(TRIM(level_text), '') AS level,
    NULLIF(TRIM(start_date_text), '')::DATE AS start_date,
    NULLIF(TRIM(end_date_text), '')::DATE AS end_date,
    NULLIF(TRIM(bonus_match_name_text), '') AS bonus_match_name,
    NULLIF(REGEXP_REPLACE(no_of_months_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS no_of_months,
    NULLIF(REGEXP_REPLACE(january_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS january,
    NULLIF(REGEXP_REPLACE(february_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS february,
    NULLIF(REGEXP_REPLACE(march_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS march,
    NULLIF(REGEXP_REPLACE(april_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS april,
    NULLIF(REGEXP_REPLACE(may_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS may,
    NULLIF(REGEXP_REPLACE(june_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS june,
    NULLIF(REGEXP_REPLACE(july_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS july,
    NULLIF(REGEXP_REPLACE(august_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS august,
    NULLIF(REGEXP_REPLACE(september_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS september,
    NULLIF(REGEXP_REPLACE(october_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS october,
    NULLIF(REGEXP_REPLACE(november_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS november,
    NULLIF(REGEXP_REPLACE(december_text, '[^0-9.\-]', '', 'g'), '')::NUMERIC AS december,
    NULLIF(TRIM(extra_text), '') AS extra_col,
    NOW() AS loaded_at
FROM raw.ops_admin_exec_personnel_2026;


-- =========================================================
-- QUERY 2: Full Cost Breakdown (Salary + Benefits + SW + T&E)
-- =========================================================
-- What this shows:
-- This query expands beyond salary and shows the full cost of the team,
-- including benefits, software spend, and travel & expenses.
--
-- Why this matters:
-- Leadership doesn’t just care about salaries —
-- this shows the true cost of running the team.

SELECT
    COUNT(*) AS headcount,
    ROUND(SUM(total_salary_paid), 2) AS total_salary_paid,
    ROUND(SUM(COALESCE(annual_benefits_cost, 0)), 2) AS total_benefits,
    ROUND(SUM(COALESCE(annual_sw_exp, 0)), 2) AS total_software_cost,
    ROUND(SUM(COALESCE(annual_te, 0)), 2) AS total_te,
    ROUND(SUM(COALESCE(total_cost, 0)), 2) AS total_team_cost
FROM analytics.ops_admin_exec_personnel_2026_clean
WHERE team = 'Ops/Admin/Exec';