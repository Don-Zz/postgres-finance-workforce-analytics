-- 16_total_cost_summary_with_commission.sql
-- Step 3: Add commissions into total cost summary (monthly)
-- Outputs both ALL commission and MATCHED-only commission for auditability.

BEGIN;

-- 1) Monthly payroll cost (salary + benefits) using the clean payroll table.
-- Assumes base_salary_annual and benefits_rate exist in analytics.budget_master_clean
-- Converts annual to monthly: annual / 12
CREATE OR REPLACE VIEW analytics.payroll_cost_2025_monthly AS
SELECT
  DATE_TRUNC('month', d.month_start)::date AS month_date,
  SUM(b.base_salary_annual / 12.0) AS payroll_salary_monthly,
  SUM((b.base_salary_annual / 12.0) * COALESCE(b.benefits_rate, 0)) AS payroll_benefits_monthly,
  SUM((b.base_salary_annual / 12.0) * (1 + COALESCE(b.benefits_rate, 0))) AS payroll_total_monthly
FROM analytics.budget_master_clean b
-- generate months for 2025
CROSS JOIN LATERAL (
  SELECT generate_series('2025-01-01'::date, '2025-12-01'::date, interval '1 month') AS month_start
) d
-- active employment logic (if end_date is null, treat as active through 2025)
WHERE (b.start_date IS NULL OR b.start_date <= (d.month_start + interval '1 month' - interval '1 day')::date)
  AND (b.end_date   IS NULL OR b.end_date   >= d.month_start::date)
GROUP BY 1
ORDER BY 1;


-- 2) Monthly commission totals from your existing summary view
CREATE OR REPLACE VIEW analytics.commission_cost_2025_monthly AS
SELECT
  commission_month_date::date AS month_date,
  commission_total AS commission_total_all,
  commission_total_matched AS commission_total_matched,
  commission_total_unmatched AS commission_total_unmatched
FROM analytics.commission_2025_summary_monthly
ORDER BY 1;


-- 3) Final monthly total cost view: Payroll + Commission (and leaves room for Vendors later)
CREATE OR REPLACE VIEW analytics.total_cost_2025_monthly_with_commission AS
SELECT
  p.month_date,

  -- payroll
  p.payroll_salary_monthly,
  p.payroll_benefits_monthly,
  p.payroll_total_monthly,

  -- commission
  COALESCE(c.commission_total_all, 0) AS commission_total_all,
  COALESCE(c.commission_total_matched, 0) AS commission_total_matched,
  COALESCE(c.commission_total_unmatched, 0) AS commission_total_unmatched,

  -- total cost (two versions)
  (p.payroll_total_monthly + COALESCE(c.commission_total_all, 0)) AS total_cost_including_commission_all,
  (p.payroll_total_monthly + COALESCE(c.commission_total_matched, 0)) AS total_cost_including_commission_matched_only

FROM analytics.payroll_cost_2025_monthly p
LEFT JOIN analytics.commission_cost_2025_monthly c
  ON c.month_date = p.month_date
ORDER BY p.month_date;

COMMIT;

-- ---- QA ----
-- 1) See monthly totals
-- SELECT * FROM analytics.total_cost_2025_monthly_with_commission;

-- 2) Annual rollup
-- SELECT
--   SUM(payroll_total_monthly) AS payroll_total_year,
--   SUM(commission_total_all) AS commission_total_all_year,
--   SUM(commission_total_matched) AS commission_total_matched_year,
--   SUM(total_cost_including_commission_all) AS total_cost_all_year,
--   SUM(total_cost_including_commission_matched_only) AS total_cost_matched_only_year
-- FROM analytics.total_cost_2025_monthly_with_commission;


SELECT * FROM analytics.total_cost_2025_monthly_with_commission;

-- Annual rollup
SELECT
  SUM(payroll_total_monthly) AS payroll_total_year,
  SUM(commission_total_all) AS commission_total_all_year,
  SUM(commission_total_matched) AS commission_total_matched_year,
  SUM(commission_total_unmatched) AS commission_total_unmatched_year,
  SUM(total_cost_including_commission_all) AS total_cost_all_year
FROM analytics.total_cost_2025_monthly_with_commission;




-- 3) Employee-level audit: For a given employee, see how salary + benefits + commission add up on an annual basis.
SELECT
  b.employee_id,
  b.first_name,
  b.last_name,
  b.team,
  b.role_title,
  b.employment_type,

  COALESCE(b.base_salary_annual, 0) AS salary_annual,
  COALESCE(b.base_salary_annual, 0) * COALESCE(b.benefits_rate, 0) AS benefits_annual,
  COALESCE(SUM(c.commission_amount), 0) AS commission_annual,

  COALESCE(b.base_salary_annual, 0)
  + (COALESCE(b.base_salary_annual, 0) * COALESCE(b.benefits_rate, 0))
  + COALESCE(SUM(c.commission_amount), 0) AS total_cost_annual

FROM analytics.budget_master_clean b
LEFT JOIN analytics.commission_2025_joined_payroll c
  ON c.employee_id = b.employee_id
 AND c.join_status = 'MATCHED'
 AND c.commission_year = 2025
GROUP BY
  b.employee_id, b.first_name, b.last_name, b.team, b.role_title, b.employment_type,
  b.base_salary_annual, b.benefits_rate
ORDER BY
  total_cost_annual DESC;







-- 3) Employee-level audit: For a given employee, see how salary + benefits + commission add up on an annual basis.
SELECT
  b.employee_id,
  b.first_name,
  b.last_name,
  COALESCE(b.base_salary_annual, 0) AS salary_annual,
  COALESCE(b.base_salary_annual, 0) * COALESCE(b.benefits_rate, 0) AS benefits_annual,
  COALESCE(SUM(c.commission_amount), 0) AS commission_annual,
  COALESCE(b.base_salary_annual, 0)
    + (COALESCE(b.base_salary_annual, 0) * COALESCE(b.benefits_rate, 0))
    + COALESCE(SUM(c.commission_amount), 0) AS total_cost_annual
FROM analytics.budget_master_clean b
LEFT JOIN analytics.commission_2025_joined_payroll c
  ON c.employee_id = b.employee_id
 AND c.join_status = 'MATCHED'
 AND c.commission_year = 2025
WHERE b.employee_id = 'employee@example.com'
GROUP BY b.employee_id, b.first_name, b.last_name, b.base_salary_annual, b.benefits_rate;



