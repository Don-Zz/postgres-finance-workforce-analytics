# PostgreSQL Finance & Workforce Analytics Warehouse

Portfolio project demonstrating how PostgreSQL can be used to build a practical finance and people-operations analytics warehouse from raw business files.

The SQL in this project models a workflow for cleaning payroll, vendor, commission, travel and expense, and 2026 planning data into reporting-ready tables and executive views. It is designed to showcase data extraction, transformation, normalization, cost allocation, scenario modeling, and audit-friendly analytics in PostgreSQL.

> Note: raw CSV and spreadsheet inputs are intentionally excluded from this repository because they may contain private employee, payroll, vendor, or budget information. The repository focuses on the database design, SQL transformations, and analytics logic.

## What This Project Is Built For

This project turns messy finance and workforce inputs into an analytics layer that can answer questions such as:

- What is the company's monthly burn for payroll, vendors, commissions, and T&E?
- How do employee costs roll up by team, role, and employment type?
- Which commission rows match payroll employees, and which need manual review?
- What is software/vendor spend per employee and by department?
- How do 2025 actuals compare with 2026 planning assumptions?
- What executive-level dashboard views are needed for monthly and annual reporting?

## Architecture

The SQL follows a small warehouse pattern:

- `raw` schema: landing tables for imported CSV files.
- `analytics` schema: cleaned tables, dimensions, facts, bridge tables, QA checks, and reporting views.
- Employee dimension: `analytics.dim_employee` built from cleaned payroll/budget data.
- Cost facts: monthly payroll, vendor, commission, and T&E cost views.
- Reporting marts: monthly burn, annual spend, vendor dashboard, cost per employee, and executive insights.

```mermaid
flowchart LR
    A["Raw CSV exports"] --> B["raw schema"]
    B --> C["Clean analytics tables"]
    C --> D["Employee dimension"]
    C --> E["Commission matching bridge"]
    D --> F["Monthly cost facts"]
    E --> F
    C --> F
    F --> G["Executive reporting views"]
    F --> H["Scenario analysis"]
    G --> I["Dashboards / portfolio queries"]
```

## PostgreSQL Skills Demonstrated

- Schema design with `raw` and `analytics` layers.
- `CREATE TABLE`, `CREATE VIEW`, `CREATE OR REPLACE VIEW`, and indexed lookup tables.
- CSV ingestion patterns with `COPY`.
- Data type conversion from text into `DATE`, `NUMERIC`, and normalized fields.
- Text cleanup with `TRIM`, `LOWER`, `SPLIT_PART`, `REGEXP_REPLACE`, and `REGEXP_SPLIT_TO_ARRAY`.
- Employee-name normalization and deterministic matching keys.
- Bridge table design for manual commission-to-employee overrides.
- `INSERT ... SELECT`, `TRUNCATE`, and `ON CONFLICT DO UPDATE` upsert logic.
- Monthly time-series generation with `generate_series`.
- Cost allocation logic for payroll, benefits, vendors, commissions, software, and T&E.
- Aggregation with `SUM`, `COUNT`, `COUNT DISTINCT`, `FILTER`, and grouped reporting views.
- Joins across payroll, commissions, vendors, and planning datasets.
- Scenario modeling with baseline, adjusted, and delta cost outputs.
- QA and reconciliation views comparing source totals to fact-table totals.

## Repository Guide

| Path | Purpose |
| --- | --- |
| `sql/00_rename_tables.sql` - `sql/05_create_analytics_table.sql` | Payroll/budget raw import and cleaned employee cost table setup. |
| `sql/06_create_raw_vendors_table.sql` - `sql/11_total_cost_summary.sql` | Vendor/software spend import, cleanup, and cost summary views. |
| `sql/12_create_commission_table.sql` - `sql/17_step4_employee_normalization.sql` | Commission ingestion, employee matching, normalized employee dimension, and joined commission views. |
| `sql/18_step5_fact_cost_monthly.sql` - `sql/20_testing_metrics.sql` | Unified monthly cost facts and testing metrics. |
| `sql/21_v_software_cost_per_employee_by_department_2025.sql` - `sql/29_build_exec_qa_checks.sql` | Software allocation, T&E costs, monthly burn views, and QA checks. |
| `sql/30_build_exec_dashboard_queries.sql` - `sql/34_exec_ops_insights.sql` | Executive dashboard, annual views, and 2026 Ops/Admin/Exec planning insights. |
| `sql/logical_data_model` | Plain-English explanation of the core data model. |
| `docs/architecture.md` | More detailed architecture and object flow. |
| `docs/sql-inventory.md` | Summary of major SQL objects and techniques used. |

## Data Model Highlights

- `analytics.budget_master_clean`: cleaned employee/payroll source with salary, benefits, team, role, and employment dates.
- `analytics.dim_employee`: canonical employee dimension keyed by `employee_id`.
- `analytics.employee_commission_name_map`: governance bridge for manual name-to-employee matching.
- `analytics.commission_2025_clean`: typed and normalized commission data.
- `analytics.commission_2025_joined_payroll`: enriched commission view with employee attributes and match diagnostics.
- `analytics.fact_cost_monthly_2025`: unified monthly cost view across payroll, vendors, commissions, and T&E.
- `analytics.scenario`: scenario-control table for cost planning adjustments.
- `analytics.v_exec_qa_checks_2025`: reconciliation checks for executive reporting confidence.

## How To Use

1. Create a PostgreSQL database.
2. Run the scripts in numeric order from the `sql/` folder.
3. Update local `COPY` file paths in import scripts to point to your own CSV files.
4. Run the QA scripts before using the reporting views.

Because raw data is excluded, the project is best reviewed as a SQL analytics engineering portfolio. To run it end-to-end, provide sanitized CSVs with matching column structures.

## Suggested Portfolio Framing

This project demonstrates hands-on analytics engineering work: cleaning operational data, building reusable reporting views, designing employee and cost dimensions, reconciling source totals, and creating executive-ready finance metrics using PostgreSQL.
