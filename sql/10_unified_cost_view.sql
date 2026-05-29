CREATE OR REPLACE VIEW analytics.v_total_cost_structure AS

-- 1) Payroll base (salary only)
SELECT
  'payroll_base' AS cost_type,
  team AS team_or_category,
  SUM(base_salary_annual / 12.0)::NUMERIC(12,2) AS monthly_cost,
  SUM(base_salary_annual)::NUMERIC(12,2) AS annual_cost
FROM analytics.budget_master_clean
GROUP BY team

UNION ALL

-- 2) Payroll + benefits (only apply benefits if uses_benefits = true)
SELECT
  'payroll_plus_benefits' AS cost_type,
  team AS team_or_category,
  SUM(
    (base_salary_annual * (1 + COALESCE(benefits_rate,0) * CASE WHEN uses_benefits THEN 1 ELSE 0 END)) / 12.0
  )::NUMERIC(12,2) AS monthly_cost,
  SUM(
    base_salary_annual * (1 + COALESCE(benefits_rate,0) * CASE WHEN uses_benefits THEN 1 ELSE 0 END)
  )::NUMERIC(12,2) AS annual_cost
FROM analytics.budget_master_clean
GROUP BY team

UNION ALL

-- 3) Vendors (by category)
SELECT
  'vendors' AS cost_type,
  COALESCE(NULLIF(category,''), 'Uncategorized') AS team_or_category,
  SUM(avg_monthly_spend_2025)::NUMERIC(12,2) AS monthly_cost,
  SUM(total_spend_2025)::NUMERIC(12,2) AS annual_cost
FROM analytics.vendors_2025_clean
GROUP BY 2;




SELECT *
FROM analytics.v_total_cost_structure
ORDER BY cost_type, annual_cost DESC;