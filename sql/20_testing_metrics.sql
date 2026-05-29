WITH employee_count AS (
    SELECT COUNT(*) AS total_employees
    FROM analytics.dim_employee
    WHERE 
        (start_date IS NULL OR start_date <= '2025-12-31'::date)
        AND
        (end_date IS NULL OR end_date >= '2025-01-01'::date)
),

vendor_spend AS (
    SELECT
        vendor_name,
        COALESCE(total_spend_2025, 0) AS total_spend_2025
    FROM analytics.vendors_2025_clean
)

SELECT
    v.vendor_name,
    v.total_spend_2025,
    e.total_employees,
    ROUND(
        v.total_spend_2025 / NULLIF(e.total_employees, 0),
        2
    ) AS avg_spend_per_employee_2025
FROM vendor_spend v
CROSS JOIN employee_count e
ORDER BY avg_spend_per_employee_2025 DESC;