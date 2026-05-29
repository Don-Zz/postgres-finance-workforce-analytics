CREATE OR REPLACE VIEW analytics.v_total_cost_summary AS
SELECT
  cost_type,
  SUM(monthly_cost)::NUMERIC(12,2) AS total_monthly_cost,
  SUM(annual_cost)::NUMERIC(12,2) AS total_annual_cost
FROM analytics.v_total_cost_structure
GROUP BY cost_type
ORDER BY cost_type;


SELECT * FROM analytics.v_total_cost_summary;


SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'analytics'
AND table_name = 'ACTUAL_TABLE_NAME_HERE';