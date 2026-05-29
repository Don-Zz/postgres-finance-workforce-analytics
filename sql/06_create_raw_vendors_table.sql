DROP TABLE IF EXISTS raw.vendors_2025;

CREATE TABLE raw.vendors_2025 (
  vendor_id TEXT,
  vendor_name TEXT,
  canonical_vendor_name TEXT,
  parent_vendor_name TEXT,
  category TEXT,
  department_owner TEXT,
  total_spend_2025 TEXT,
  avg_monthly_spend_2025 TEXT,
  payments_2025 TEXT,
  recurring_flag TEXT,
  active_flag TEXT,
  source TEXT,
  notes TEXT
);

SELECT current_database();