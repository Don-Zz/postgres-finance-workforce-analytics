-- 12_create_raw_commission_table.sql
-- Creates the raw commission table (2025)

DROP TABLE IF EXISTS raw.commission_2025;

CREATE TABLE commission_2025 (
  employee_order           numeric,
  employee_name            text,
  role_code                text,
  role_group               text,
  commission_year          int,
  commission_month         int,
  commission_month_date    date,
  commission_amount        numeric
);




DROP TABLE IF EXISTS commission_2025_stage;

CREATE TABLE commission_2025_stage (
  employee_order            text,
  employee_name             text,
  role_code                 text,
  role_group                text,
  commission_year           text,
  commission_month          text,
  commission_month_date     text,
  commission_amount         text
);