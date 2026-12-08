-- Profiling: bronze.ppd_raw (2025 Price Paid Data)
-- Run in the BigQuery console with Maximum bytes billed = 10 GB.
-- Results are recorded in docs/data_quality.md

-- 1. Rows per month
SELECT SUBSTR(date_of_transfer, 1, 7) AS month, COUNT(*) AS sales
FROM bronze.ppd_raw
GROUP BY month
ORDER BY month;

-- 2. Category/status/property type split
SELECT ppd_category, record_status, property_type, COUNT(*) AS sales
FROM bronze.ppd_raw
GROUP BY 1, 2, 3
ORDER BY sales DESC;

-- 3. Price range and outliers
SELECT
  MIN(SAFE_CAST(price AS INT64)) AS min_price,
  MAX(SAFE_CAST(price AS INT64)) AS max_price,
  APPROX_QUANTILES(SAFE_CAST(price AS INT64), 2)[OFFSET(1)] AS median_price,
  COUNTIF(SAFE_CAST(price AS INT64) < 10000) AS under_10k,
  COUNTIF(SAFE_CAST(price AS INT64) > 5000000) AS over_5m,
  COUNTIF(SAFE_CAST(price AS INT64) IS NULL) AS unparseable
FROM bronze.ppd_raw;

-- 4. Missing values
SELECT
  COUNTIF(postcode IS NULL OR TRIM(postcode) = '') AS no_postcode,
  COUNTIF(paon IS NULL OR TRIM(paon) = '') AS no_house_number,
  COUNTIF(street IS NULL OR TRIM(street) = '') AS no_street
FROM bronze.ppd_raw;

-- 5. Format check (IDs in braces? date format?)
SELECT transaction_id, date_of_transfer, postcode
FROM bronze.ppd_raw
LIMIT 5;
