# SQL Inventory

## Core Build Order

| Step | File | Main Purpose |
| --- | --- | --- |
| 00-05 | `sql/00_rename_tables.sql` through `sql/05_create_analytics_table.sql` | Create schemas, import payroll/budget data, and build cleaned payroll analytics table. |
| 06-11 | `sql/06_create_raw_vendors_table.sql` through `sql/11_total_cost_summary.sql` | Import and clean vendor/software spend, then build vendor and total-cost views. |
| 12-17 | `sql/12_create_commission_table.sql` through `sql/17_step4_employee_normalization.sql` | Import commissions, normalize employee names, build employee dimension, and join commissions to payroll. |
| 18-20 | `sql/18_step5_fact_cost_monthly.sql` through `sql/20_testing_metrics.sql` | Build unified monthly cost facts and testing metrics. |
| 21-29 | `sql/21_v_software_cost_per_employee_by_department_2025.sql` through `sql/29_build_exec_qa_checks.sql` | Allocate software cost, add T&E, build burn views, and create executive QA checks. |
| 30-34 | `sql/30_build_exec_dashboard_queries.sql` through `sql/34_exec_ops_insights.sql` | Build monthly, annual, executive, and 2026 planning views. |

## Notable Database Objects

| Object | Type | Purpose |
| --- | --- | --- |
| `raw.budget_master` / `raw.payroll_2025` | Table | Raw payroll/budget source landing. |
| `analytics.budget_master_clean` | Table | Cleaned employee payroll and budget fields. |
| `analytics.dim_employee` | Table | Canonical employee dimension with normalized matching keys. |
| `raw.commission_2025` | Table | Raw commission transactions. |
| `analytics.commission_2025_clean` | Table | Typed and normalized commission data. |
| `analytics.employee_commission_name_map` | Table | Manual override bridge for commission employee matching. |
| `analytics.commission_2025_joined_payroll` | View | Commission facts enriched with employee attributes and match diagnostics. |
| `analytics.payroll_cost_2025_monthly` | View | Monthly payroll and benefit cost. |
| `analytics.vendors_cost_2025_monthly` | View | Monthly vendor/software cost. |
| `analytics.commission_cost_2025_monthly` | View | Monthly commission cost. |
| `analytics.te_cost_2025_monthly` | View | Monthly travel and expense cost. |
| `analytics.fact_cost_monthly_2025` | View | Unified monthly company cost fact. |
| `analytics.scenario` | Table | Scenario inputs for adjusted cost planning. |
| `analytics.fact_cost_monthly_2025_scenario` | View | Baseline vs scenario-adjusted monthly costs. |
| `analytics.v_exec_qa_checks_2025` | View | Source-to-fact reconciliation checks. |

## PostgreSQL Techniques Used

- `COPY` for CSV ingestion.
- `CREATE SCHEMA IF NOT EXISTS` for warehouse layering.
- `DROP TABLE IF EXISTS` and `DROP VIEW IF EXISTS` for repeatable local development.
- `CREATE TABLE AS` for transformation outputs.
- `CREATE OR REPLACE VIEW` for reusable reporting logic.
- `INSERT INTO ... SELECT` for table population.
- `ON CONFLICT DO UPDATE` for employee-dimension upserts.
- `CREATE INDEX IF NOT EXISTS` for lookup and name-match performance.
- `generate_series` for monthly date-spine creation.
- `CROSS JOIN LATERAL` for employee-month payroll expansion.
- `LEFT JOIN` matching across raw, clean, bridge, and dimension layers.
- `COALESCE` for defaulting incomplete financial fields.
- `CASE` for match diagnostics and classification logic.
- `REGEXP_REPLACE` and `REGEXP_SPLIT_TO_ARRAY` for deterministic text normalization.
- `FILTER` in aggregates for matched/unmatched commission reporting.
- `ROUND`, `SUM`, `COUNT`, and `COUNT DISTINCT` for dashboard-ready metrics.

## Portfolio Talking Points

- Built an end-to-end PostgreSQL analytics workflow from raw operational files to executive reporting.
- Designed a canonical employee dimension and matching logic for imperfect source-system names.
- Created monthly cost facts across payroll, benefits, vendors, commissions, and T&E.
- Added reconciliation checks to make executive finance numbers auditable.
- Built scenario-modeling foundations for planning and budget analysis.
