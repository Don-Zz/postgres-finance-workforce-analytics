# Architecture

This project uses PostgreSQL as a lightweight analytics warehouse for finance and people-operations reporting.

## Layer 1: Raw Landing

The `raw` schema stores imported CSV-style data with minimal transformation. Examples include:

- payroll and budget master data
- vendor/software spend
- commission transactions
- travel and expense data
- 2026 Ops/Admin/Exec planning data

These tables preserve source structure so downstream transformations can be audited.

## Layer 2: Clean Analytics Tables

The `analytics` schema standardizes source data into typed, queryable structures.

Key patterns:

- cast currency and numeric text into `NUMERIC`
- cast date strings into `DATE`
- normalize names and departments
- create repeatable employee keys
- preserve source columns where useful for traceability

## Layer 3: Dimensions and Bridges

The core dimension is `analytics.dim_employee`, keyed by `employee_id`.

The commission source uses employee names instead of reliable employee IDs, so the project creates:

- normalized full-name keys
- normalized first-and-last-token keys
- `analytics.employee_commission_name_map` for manual override governance

This shows both automated matching and controlled exception handling.

## Layer 4: Monthly Cost Facts

The monthly fact layer turns multiple sources into a consistent month grain.

Major cost categories include:

- payroll salary
- payroll benefits
- vendor/software spend
- commissions
- travel and expense

`generate_series` creates the 2025 month spine, and views join source-specific monthly totals into unified reporting views.

## Layer 5: Executive Marts

The final layer contains dashboard-friendly views:

- monthly total spend
- monthly burn by category
- annual spend by category and subcategory
- vendor dashboard
- cost per employee
- software allocation by team
- executive QA checks
- 2026 Ops/Admin/Exec planning summaries

## Quality Controls

The project includes reconciliation views that compare source totals against transformed fact totals. This is important for finance reporting because it separates transformation logic from validation logic and makes mismatches visible.
