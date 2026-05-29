-- Create raw T&E table (all text, no cleaning yet)

CREATE TABLE raw.te_2025 (
    year TEXT,
    month_date TEXT,
    category TEXT,
    subcategory TEXT,
    amount TEXT,
    cost_category TEXT,
    leadership_category TEXT,
    distribution_account_raw TEXT
);


SELECT *
FROM raw.te_2025;


CREATE TABLE IF NOT EXISTS raw.te_2025_test (id TEXT);

SELECT * FROM raw.te_2025;


DROP TABLE IF EXISTS raw.te_2025_test;

CREATE TABLE raw.te_2025_test (
  id TEXT
);

INSERT INTO raw.te_2025_test (id)
VALUES ('worked');

SELECT * 
FROM raw.te_2025_test;



CREATE TABLE IF NOT EXISTS raw.te_2025 (
    year TEXT,
    month_date TEXT,
    category TEXT,
    subcategory TEXT,
    amount TEXT,
    cost_category TEXT,
    leadership_category TEXT,
    distribution_account_raw TEXT
);

SELECT *
FROM raw.te_2025;


SELECT 'SUCCESS' AS status;


COPY raw.te_2025
FROM '/path/to/data/TE_2025.csv'
DELIMITER ','
CSV HEADER;

