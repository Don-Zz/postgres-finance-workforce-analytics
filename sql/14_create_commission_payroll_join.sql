CREATE TABLE IF NOT EXISTS analytics.employee_commission_name_map (
  commission_employee_name_raw TEXT PRIMARY KEY,
  employee_id TEXT NOT NULL,
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_employee_commission_name_map_employee_id
  ON analytics.employee_commission_name_map (employee_id);




-- create the join view
CREATE OR REPLACE VIEW analytics.commission_2025_joined_payroll AS
WITH payroll_dim AS (
  SELECT
    b.employee_id,
    b.first_name,
    b.last_name,
    b.team,
    b.role_title,
    b.employment_type,
    b.base_salary_annual,
    b.benefits_rate,
    b.start_date,
    b.end_date,

    LOWER(
      REGEXP_REPLACE(
        TRIM(COALESCE(b.first_name,'') || ' ' || COALESCE(b.last_name,'')),
        '[^a-z0-9]+',
        '',
        'g'
      )
    ) AS payroll_name_key,

    LOWER(
      REGEXP_REPLACE(
        TRIM(
          (REGEXP_SPLIT_TO_ARRAY(TRIM(COALESCE(b.first_name,'') || ' ' || COALESCE(b.last_name,'')), '\s+'))[1]
          || ' ' ||
          (REGEXP_SPLIT_TO_ARRAY(TRIM(COALESCE(b.first_name,'') || ' ' || COALESCE(b.last_name,'')), '\s+'))[
            ARRAY_LENGTH(REGEXP_SPLIT_TO_ARRAY(TRIM(COALESCE(b.first_name,'') || ' ' || COALESCE(b.last_name,'')), '\s+'), 1)
          ]
        ),
        '[^a-z0-9]+',
        '',
        'g'
      )
    ) AS payroll_firstlast_key

  FROM analytics.budget_master_clean b
),
commission_base AS (
  SELECT
    c.employee_order,
    c.employee_name,
    c.role_code,
    c.role_group,
    c.commission_year,
    c.commission_month,
    c.commission_month_date,
    c.commission_amount,

    TRIM(SPLIT_PART(COALESCE(c.employee_name,''), '(', 1)) AS employee_name_clean,

    LOWER(
      REGEXP_REPLACE(
        TRIM(SPLIT_PART(COALESCE(c.employee_name,''), '(', 1)),
        '[^a-z0-9]+',
        '',
        'g'
      )
    ) AS commission_name_key,

    LOWER(
      REGEXP_REPLACE(
        TRIM(
          (REGEXP_SPLIT_TO_ARRAY(TRIM(SPLIT_PART(COALESCE(c.employee_name,''), '(', 1)), '\s+'))[1]
          || ' ' ||
          (REGEXP_SPLIT_TO_ARRAY(TRIM(SPLIT_PART(COALESCE(c.employee_name,''), '(', 1)), '\s+'))[
            ARRAY_LENGTH(REGEXP_SPLIT_TO_ARRAY(TRIM(SPLIT_PART(COALESCE(c.employee_name,''), '(', 1)), '\s+'), 1)
          ]
        ),
        '[^a-z0-9]+',
        '',
        'g'
      )
    ) AS commission_firstlast_key

  FROM commission_2025 c
),
mapped AS (
  SELECT
    cb.*,
    m.employee_id AS mapped_employee_id
  FROM commission_base cb
  LEFT JOIN analytics.employee_commission_name_map m
    ON m.commission_employee_name_raw = cb.employee_name
)
SELECT
  m.*,
  COALESCE(
    m.mapped_employee_id,
    p_exact.employee_id,
    p_fl.employee_id
  ) AS employee_id,

  CASE
    WHEN m.mapped_employee_id IS NOT NULL THEN 'MAP_OVERRIDE'
    WHEN p_exact.employee_id IS NOT NULL THEN 'NAME_KEY_EXACT'
    WHEN p_fl.employee_id IS NOT NULL THEN 'NAME_KEY_FIRSTLAST'
    ELSE 'UNMATCHED'
  END AS match_method,

  CASE
    WHEN COALESCE(m.mapped_employee_id, p_exact.employee_id, p_fl.employee_id) IS NULL THEN 'UNMATCHED'
    ELSE 'MATCHED'
  END AS join_status,

  COALESCE(p_exact.team, p_fl.team) AS team,
  COALESCE(p_exact.role_title, p_fl.role_title) AS role_title,
  COALESCE(p_exact.employment_type, p_fl.employment_type) AS employment_type,
  COALESCE(p_exact.base_salary_annual, p_fl.base_salary_annual) AS base_salary_annual,
  COALESCE(p_exact.benefits_rate, p_fl.benefits_rate) AS benefits_rate

FROM mapped m
LEFT JOIN payroll_dim p_exact
  ON m.mapped_employee_id IS NULL
 AND m.commission_name_key = p_exact.payroll_name_key
LEFT JOIN payroll_dim p_fl
  ON m.mapped_employee_id IS NULL
 AND p_exact.employee_id IS NULL
 AND m.commission_firstlast_key = p_fl.payroll_firstlast_key;




SELECT match_method, COUNT(*)
FROM analytics.commission_2025_joined_payroll
GROUP BY 1
ORDER BY 2 DESC;


SELECT DISTINCT employee_name
FROM analytics.commission_2025_joined_payroll
WHERE join_status = 'UNMATCHED'
ORDER BY 1;


SELECT COUNT(DISTINCT employee_name) AS distinct_unmatched_names
FROM analytics.commission_2025_joined_payroll
WHERE join_status = 'UNMATCHED';


-- Show the unmatched names (top 50)
SELECT DISTINCT employee_name
FROM analytics.commission_2025_joined_payroll
WHERE join_status = 'UNMATCHED'
ORDER BY 1
LIMIT 50;



SELECT employee_id, first_name, last_name, team
FROM analytics.budget_master_clean
WHERE LOWER(first_name) = 'alex'
  AND LOWER(last_name) LIKE 'ros%';



INSERT INTO analytics.employee_commission_name_map
  (commission_employee_name_raw, employee_id, notes)
VALUES
  ('Sample Employee (EE-CSM)', 'sample.employee@example.com', 'Name typo in commission source; mapped to payroll email')
ON CONFLICT (commission_employee_name_raw)
DO UPDATE SET
  employee_id = EXCLUDED.employee_id,
  notes = EXCLUDED.notes;



SELECT match_method, COUNT(*)
FROM analytics.commission_2025_joined_payroll
GROUP BY 1
ORDER BY 2 DESC;


SELECT employee_name, COUNT(*) AS rows_unmatched
FROM analytics.commission_2025_joined_payroll
WHERE join_status = 'UNMATCHED'
GROUP BY 1
ORDER BY 2 DESC, 1;