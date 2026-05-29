-- 05_create_analytics_table.sql
-- Make sure you're connected to budgetdb (bottom bar should show budgetdb)

DROP TABLE IF EXISTS analytics.budget_master_clean;

CREATE TABLE analytics.budget_master_clean (
  employee_id TEXT,
  first_name TEXT,
  last_name TEXT,
  date_of_birth DATE,
  location TEXT,
  email TEXT,
  team TEXT,
  base_salary_annual NUMERIC,
  comp_structure TEXT,
  benefits_rate NUMERIC,
  tenure_days INTEGER,
  uses_benefits BOOLEAN,
  role_title TEXT,
  employment_type TEXT,
  start_date DATE,
  end_date DATE,
  notes TEXT,
  age INTEGER,
  eligible_maternity BOOLEAN,
  eligible_paternity BOOLEAN,
  manager TEXT,
  department TEXT
);

-- Load + clean from raw (handles %, blanks, weird booleans like ?)
INSERT INTO analytics.budget_master_clean (
  employee_id, first_name, last_name, date_of_birth, location, email, team,
  base_salary_annual, comp_structure, benefits_rate, tenure_days, uses_benefits,
  role_title, employment_type, start_date, end_date, notes, age,
  eligible_maternity, eligible_paternity, manager, department
)
SELECT
  NULLIF(employee_id,'')                            AS employee_id,
  NULLIF(first_name,'')                             AS first_name,
  NULLIF(last_name,'')                              AS last_name,
  NULLIF(date_of_birth,'')::date                    AS date_of_birth,
  NULLIF(location,'')                               AS location,
  NULLIF(email,'')                                  AS email,
  NULLIF(team,'')                                   AS team,

  NULLIF(base_salary_annual,'')::numeric            AS base_salary_annual,
  NULLIF(comp_structure,'')                         AS comp_structure,

  -- benefits_rate may come as 0.20, 20%, 0.00%, blank
  CASE
    WHEN benefits_rate IS NULL OR trim(benefits_rate) = '' THEN NULL
    WHEN benefits_rate LIKE '%\%%' THEN (replace(benefits_rate,'%','')::numeric) / 100
    ELSE benefits_rate::numeric
  END                                               AS benefits_rate,

  NULLIF(tenure_days,'')::int                       AS tenure_days,

  -- uses_benefits might be TRUE/FALSE, true/false, 1/0, yes/no, ?
  CASE
    WHEN uses_benefits IS NULL OR trim(uses_benefits) = '' THEN NULL
    WHEN lower(trim(uses_benefits)) IN ('true','t','1','yes','y') THEN TRUE
    WHEN lower(trim(uses_benefits)) IN ('false','f','0','no','n') THEN FALSE
    ELSE NULL
  END                                               AS uses_benefits,

  NULLIF(role_title,'')                             AS role_title,
  NULLIF(employment_type,'')                        AS employment_type,
  NULLIF(start_date,'')::date                       AS start_date,
  NULLIF(end_date,'')::date                         AS end_date,
  NULLIF(notes,'')                                  AS notes,
  NULLIF(age,'')::int                               AS age,

  CASE
    WHEN eligible_maternity IS NULL OR trim(eligible_maternity) = '' THEN NULL
    WHEN lower(trim(eligible_maternity)) IN ('true','t','1','yes','y') THEN TRUE
    WHEN lower(trim(eligible_maternity)) IN ('false','f','0','no','n') THEN FALSE
    ELSE NULL
  END                                               AS eligible_maternity,

  CASE
    WHEN eligible_paternity IS NULL OR trim(eligible_paternity) = '' THEN NULL
    WHEN lower(trim(eligible_paternity)) IN ('true','t','1','yes','y') THEN TRUE
    WHEN lower(trim(eligible_paternity)) IN ('false','f','0','no','n') THEN FALSE
    ELSE NULL
  END                                               AS eligible_paternity,

  NULLIF(manager,'')                                AS manager,
  NULLIF(department,'')                             AS department
FROM raw.budget_master;

-- sanity checks
SELECT COUNT(*) AS raw_count FROM raw.budget_master;
SELECT COUNT(*) AS clean_count FROM analytics.budget_master_clean;

-- quick peek
SELECT * FROM analytics.budget_master_clean LIMIT 20;


SELECT COUNT(*) FROM analytics.budget_master_clean;

----------------------------------------------
--Sanity checks

SELECT COUNT(*) AS raw_count FROM raw.budget_master;
SELECT COUNT(*) AS clean_count FROM analytics.budget_master_clean;

-- Department summary
SELECT
  team AS department,
  COUNT(*) AS headcount,
  SUM(COALESCE(base_salary_annual,0)) AS total_base_salary,
  SUM(COALESCE(base_salary_annual,0) * COALESCE(benefits_rate,0)) AS est_benefits_cost,
  SUM(COALESCE(base_salary_annual,0) * (1 + COALESCE(benefits_rate,0))) AS est_total_comp
FROM analytics.budget_master_clean
GROUP BY 1
ORDER BY est_total_comp DESC;

--Add a “Grand Total” row
SELECT
  'Grand Total' AS department,
  COUNT(*) AS headcount,
  SUM(COALESCE(base_salary_annual,0)) AS total_base_salary,
  SUM(COALESCE(base_salary_annual,0) * COALESCE(benefits_rate,0)) AS est_benefits_cost,
  SUM(COALESCE(base_salary_annual,0) * (1 + COALESCE(benefits_rate,0))) AS est_total_comp
FROM analytics.budget_master_clean;


-- Maternity Leave Scenario (10% take 6 weeks)
-- Annual cost of 10% of eligible maternity employees being paid for 6 weeks while not producing output.

SELECT
    COUNT(*) FILTER (WHERE eligible_maternity = TRUE) AS eligible_maternity_count,
    
    COUNT(*) FILTER (WHERE eligible_maternity = TRUE) * 0.10 AS projected_participants,

    SUM(
        CASE 
            WHEN eligible_maternity = TRUE 
            THEN base_salary_annual 
            ELSE 0 
        END
    ) AS total_salary_of_eligible,

    SUM(
        CASE 
            WHEN eligible_maternity = TRUE 
            THEN base_salary_annual * (6.0 / 52.0) * 0.10
            ELSE 0 
        END
    ) AS estimated_productivity_cost_6_weeks

FROM analytics.budget_master_clean;


-- Maternity Leave Scenario (10% take 6 weeks) diffrent approach with % of total salary
SELECT
  TO_CHAR(SUM(base_salary_annual), 'FM$999,999,999.00') AS total_company_salary,

  TO_CHAR(
    (
      SUM(
        CASE WHEN eligible_maternity = TRUE
          THEN base_salary_annual * (6.0/52.0) * 0.10
          ELSE 0
        END
      ) / NULLIF(SUM(base_salary_annual),0)
    ) * 100
  , 'FM999,990.00%') AS maternity_cost_pct_of_total_salary,

  TO_CHAR(
    SUM(
      CASE WHEN eligible_maternity = TRUE
        THEN base_salary_annual * (6.0/52.0) * 0.10
        ELSE 0
      END
    )
  , 'FM$999,999,999.00') AS estimated_productivity_cost_6_weeks
FROM analytics.budget_master_clean;



SELECT 
    first_name,
    last_name,
    role_title,
    team,
    base_salary_annual,
    benefits_rate,
    base_salary_annual * (1 + COALESCE(benefits_rate,0)) AS estimated_total_comp
FROM analytics.budget_master_clean
WHERE first_name ILIKE 'mohammed' AND last_name ILIKE 'beheiry';


--Scenario 1 → Fixed 6 Weeks for 4 Employees
WITH selected AS (
    SELECT base_salary_annual
    FROM analytics.budget_master_clean
    WHERE eligible_maternity = TRUE
    ORDER BY base_salary_annual DESC
    LIMIT 4
)
SELECT
    COUNT(*) AS employees_selected,
    SUM(base_salary_annual) AS total_annual_salary_of_4,
    SUM(base_salary_annual * (6.0/52.0)) AS cost_6_weeks_unproductive
FROM selected;


--Scenario 2 → Include Benefits (More Accurate Total Cost)
WITH selected AS (
    SELECT 
        base_salary_annual,
        benefits_rate
    FROM analytics.budget_master_clean
    WHERE eligible_maternity = TRUE
    ORDER BY base_salary_annual DESC
    LIMIT 4
)
SELECT
    COUNT(*) AS employees_selected,
    ROUND(
        SUM(base_salary_annual * (1 + COALESCE(benefits_rate,0)) * (6.0/52.0))
    ,2) AS cost_6_weeks_total_comp
FROM selected;


--1) What % of total salary budget is 4 people at 6 weeks?
WITH selected AS (
  SELECT base_salary_annual
  FROM analytics.budget_master_clean
  WHERE eligible_maternity = TRUE
  ORDER BY base_salary_annual DESC
  LIMIT 4
),
totals AS (
  SELECT SUM(base_salary_annual) AS total_company_salary
  FROM analytics.budget_master_clean
)
SELECT
  (SELECT COUNT(*) FROM selected) AS employees_selected,
  ROUND((SELECT SUM(base_salary_annual) FROM selected) * (6.0/52.0), 2) AS cost_6w_salary,
  ROUND((SELECT total_company_salary FROM totals), 2) AS total_company_salary,
  ROUND(
    (
      (SELECT SUM(base_salary_annual) FROM selected) * (6.0/52.0)
    ) /
    NULLIF((SELECT total_company_salary FROM totals), 0)
    * 100
  , 4) AS pct_of_total_salary;




--“4–6 weeks” range instead of fixed 6
WITH selected AS (
  SELECT base_salary_annual
  FROM analytics.budget_master_clean
  WHERE eligible_maternity = TRUE
    AND team ILIKE 'Customer Success%'
    AND age BETWEEN 25 AND 45
    AND employment_type ILIKE '%FTE%'
  ORDER BY base_salary_annual DESC
  LIMIT 4
)
SELECT
  COUNT(*) AS employees_selected,
  ROUND(SUM(base_salary_annual) * (4.0/52.0), 2) AS cost_4w_salary,
  ROUND(SUM(base_salary_annual) * (6.0/52.0), 2) AS cost_6w_salary
FROM selected;

--FTE Allocation as % of Total Company Payroll
WITH total_company AS (
    SELECT SUM(base_salary_annual) AS total_salary
    FROM analytics.budget_master_clean
),
fte_data AS (
    SELECT
        team,
        COUNT(*) AS fte_headcount,
        SUM(base_salary_annual) AS fte_salary
    FROM analytics.budget_master_clean
    WHERE employment_type = 'FTE'
    GROUP BY team
)
SELECT
    f.team,
    f.fte_headcount,
    ROUND(f.fte_salary,2) AS fte_total_salary,
    ROUND((f.fte_salary / t.total_salary) * 100, 2) AS pct_of_company_salary
FROM fte_data f
CROSS JOIN total_company t
ORDER BY pct_of_company_salary DESC;


