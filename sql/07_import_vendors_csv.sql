TRUNCATE raw.vendors_2025;

COPY raw.vendors_2025
FROM '/path/to/data/all_vendors.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', QUOTE '"', ESCAPE '"');

SELECT COUNT(*) FROM raw.vendors_2025;