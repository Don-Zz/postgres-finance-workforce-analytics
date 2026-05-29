-- 02_create_raw_table.sql
-- Creates the raw table we’ll import the CSV into

CREATE SCHEMA IF NOT EXISTS raw;

DROP TABLE IF EXISTS raw.budget_master;

CREATE TABLE raw.budget_master (
  employee_id TEXT,
  first_name TEXT,
  last_name TEXT,
  date_of_birth TEXT,
  location TEXT,
  email TEXT,
  team TEXT,
  base_salary_annual TEXT,
  comp_structure TEXT,
  benefits_rate TEXT,
  tenure_days TEXT,
  uses_benefits TEXT,
  role_title TEXT,
  employment_type TEXT,
  start_date TEXT,
  end_date TEXT,
  notes TEXT,
  age TEXT,
  eligible_maternity TEXT,
  eligible_paternity TEXT,
  manager TEXT,
  department TEXT
);

SELECT COUNT(*) FROM raw.budget_master;

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'raw';

ALTER TABLE raw.budget_master
RENAME TO payroll_master;