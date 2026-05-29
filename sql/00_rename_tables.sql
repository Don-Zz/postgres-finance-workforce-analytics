ALTER TABLE raw.payroll_master RENAME TO payroll_2025;
ALTER TABLE raw.vendors_2025 RENAME TO software_2025;


SELECT schema_name
FROM information_schema.schemata
ORDER BY schema_name;


SELECT table_schema,
       table_name
FROM information_schema.tables
WHERE table_schema IN ('raw','analytics')
  AND table_type = 'BASE TABLE'
ORDER BY table_schema, table_name;


SELECT 
    'raw.payroll_2025' AS table_name,
    COUNT(*) 
FROM raw.payroll_2025

UNION ALL

SELECT 
    'raw.software_2025',
    COUNT(*)
FROM raw.software_2025

UNION ALL

SELECT 
    'analytics.budget_master_clean',
    COUNT(*)
FROM analytics.budget_master_clean

UNION ALL

SELECT 
    'analytics.vendors_2025_clean',
    COUNT(*)
FROM analytics.vendors_2025_clean;


-- Check column structure of each table

SELECT 
    table_schema,
    table_name,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema IN ('raw','analytics')
ORDER BY table_schema, table_name, ordinal_position;


--Sanity check raw → analytics consistency
SELECT COUNT(*) FROM raw.payroll_2025;
SELECT COUNT(*) FROM analytics.budget_master_clean;


--See all views
SELECT table_schema,
       table_name
FROM information_schema.views
WHERE table_schema IN ('raw','analytics')
ORDER BY table_schema, table_name;



SELECT 
    'raw.payroll_2025' AS table_name, COUNT(*) FROM raw.payroll_2025
UNION ALL
SELECT 'raw.software_2025', COUNT(*) FROM raw.software_2025
UNION ALL
SELECT 'analytics.budget_master_clean', COUNT(*) FROM analytics.budget_master_clean
UNION ALL
SELECT 'analytics.vendors_2025_clean', COUNT(*) FROM analytics.vendors_2025_clean;