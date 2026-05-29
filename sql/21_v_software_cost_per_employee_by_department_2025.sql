CREATE OR REPLACE VIEW analytics.v_software_cost_per_employee_dept_2025 AS
WITH dept_employee_count AS (
  SELECT
    COALESCE(team, 'Unassigned') AS department,
    COUNT(DISTINCT employee_id) AS total_employees
  FROM analytics.dim_employee
  WHERE (start_date IS NULL OR start_date <= '2025-12-31'::date)
    AND (end_date   IS NULL OR end_date   >= '2025-01-01'::date)
  GROUP BY 1
),

dept_vendor_spend AS (
  -- If your vendors table already has department_owner and total_spend_2025, use it.
  SELECT
    COALESCE(department_owner, 'Unassigned') AS department,
    SUM(COALESCE(total_spend_2025, 0)) AS total_software_spend_2025
  FROM analytics.vendors_2025_clean
  GROUP BY 1
)

SELECT
  e.department,
  COALESCE(v.total_software_spend_2025, 0) AS total_software_spend_2025,
  e.total_employees,
  ROUND(
    COALESCE(v.total_software_spend_2025, 0) / NULLIF(e.total_employees, 0),
    2
  ) AS software_cost_per_employee_2025
FROM dept_employee_count e
LEFT JOIN dept_vendor_spend v
  ON v.department = e.department
ORDER BY software_cost_per_employee_2025 DESC;

---------------------------------------------------------------------

-- Quick validation queries (run manually)

SELECT * 
FROM analytics.v_software_cost_per_employee_dept_2025;


-----------------------------------------------------

CREATE OR REPLACE VIEW analytics.v_software_cost_per_employee_company_2025 AS
WITH employee_count AS (
    SELECT COUNT(*) AS total_employees
    FROM analytics.dim_employee
    WHERE (start_date IS NULL OR start_date <= '2025-12-31'::date)
      AND (end_date IS NULL OR end_date >= '2025-01-01'::date)
),
company_spend AS (
    SELECT SUM(COALESCE(total_spend_2025,0)) AS total_software_spend_2025
    FROM analytics.vendors_2025_clean
)
SELECT
    c.total_software_spend_2025,
    e.total_employees,
    ROUND(
        c.total_software_spend_2025 / NULLIF(e.total_employees,0),
        2
    ) AS software_cost_per_employee_2025
FROM company_spend c
CROSS JOIN employee_count e;