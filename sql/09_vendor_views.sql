-- 1) Top 20 vendors by spend
CREATE OR REPLACE VIEW analytics.v_top_vendors_2025 AS
SELECT
  vendor_id,
  vendor_name,
  COALESCE(NULLIF(parent_vendor_name,''), vendor_name) AS vendor_group,
  category,
  department_owner,
  total_spend_2025,
  avg_monthly_spend_2025,
  payments_2025,
  recurring_flag,
  active_flag
FROM analytics.vendors_2025_clean
ORDER BY total_spend_2025 DESC
LIMIT 20;


-- 2) Vendor monthly run rate + annualized
CREATE OR REPLACE VIEW analytics.v_vendor_monthly_runrate AS
SELECT
  vendor_id,
  vendor_name,
  category,
  total_spend_2025,
  avg_monthly_spend_2025,
  (avg_monthly_spend_2025 * 12)::NUMERIC(12,2) AS annualized_from_avg_monthly,
  (total_spend_2025 / 12)::NUMERIC(12,2) AS monthly_from_total_spend
FROM analytics.vendors_2025_clean
ORDER BY avg_monthly_spend_2025 DESC;


-- 3) Recurring vs non-recurring summary
CREATE OR REPLACE VIEW analytics.v_recurring_vs_nonrecurring AS
SELECT
  recurring_flag,
  COUNT(*) AS vendor_count,
  SUM(total_spend_2025)::NUMERIC(12,2) AS total_spend_2025,
  SUM(avg_monthly_spend_2025)::NUMERIC(12,2) AS total_avg_monthly_spend
FROM analytics.vendors_2025_clean
GROUP BY recurring_flag
ORDER BY total_spend_2025 DESC;


-- 4) Spend by category (budget-friendly)
CREATE OR REPLACE VIEW analytics.v_vendor_spend_by_category AS
SELECT
  COALESCE(NULLIF(category,''), 'Uncategorized') AS category,
  COUNT(*) AS vendor_count,
  SUM(total_spend_2025)::NUMERIC(12,2) AS total_spend_2025,
  SUM(avg_monthly_spend_2025)::NUMERIC(12,2) AS total_avg_monthly_spend
FROM analytics.vendors_2025_clean
GROUP BY 1
ORDER BY total_spend_2025 DESC;


SELECT * FROM analytics.v_top_vendors_2025;
SELECT * FROM analytics.v_vendor_spend_by_category;


SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema='analytics'
  AND table_name='budget_master_clean'
ORDER BY ordinal_position;