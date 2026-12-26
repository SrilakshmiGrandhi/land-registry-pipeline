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

-- 4. Missing values (postcode checked for NULL vs empty separately),
SELECT
  COUNT(*)                                       AS total_rows,
  COUNTIF(postcode IS NULL)                      AS postcode_true_null,
  COUNTIF(postcode = '')                         AS postcode_empty_string,
  COUNTIF(NULLIF(TRIM(postcode), '') IS NULL)    AS postcode_missing_any,
  COUNTIF(NULLIF(TRIM(paon), '') IS NULL)        AS paon_missing,
  COUNTIF(NULLIF(TRIM(street), '') IS NULL)      AS street_missing,
  COUNTIF(NULLIF(TRIM(town_city), '') IS NULL)   AS town_missing
FROM bronze.ppd_raw;

-- 5. Format check (IDs in braces? date format?)
SELECT transaction_id, date_of_transfer, postcode
FROM bronze.ppd_raw
LIMIT 5;

-- 6. Row count and uniqueness (The file has no header row; wc -l = 1,004,363 = total_rows)
SELECT
  COUNT(*)                        AS total_rows,
  COUNT(DISTINCT transaction_id)  AS distinct_ids
FROM bronze.ppd_raw;

-- 7. Format consistency across all rows
SELECT
  COUNTIF(STARTS_WITH(transaction_id, '{') AND ENDS_WITH(transaction_id, '}')) AS ids_with_braces,
  COUNTIF(LENGTH(transaction_id) != 38)    AS ids_unexpected_length,
  COUNTIF(LENGTH(date_of_transfer) != 16)  AS dates_unexpected_length
FROM bronze.ppd_raw;

-- 8. Date validation
WITH d AS (
  SELECT date_of_transfer,
         SAFE_CAST(SUBSTR(TRIM(date_of_transfer), 1, 10) AS DATE) AS transfer_date
  FROM bronze.ppd_raw
)
SELECT
  COUNT(*)                                                                  AS total_rows,
  COUNTIF(NULLIF(TRIM(date_of_transfer), '') IS NULL)                       AS missing_dates,
  COUNTIF(NULLIF(TRIM(date_of_transfer), '') IS NOT NULL AND transfer_date IS NULL) AS invalid_dates,
  COUNTIF(EXTRACT(YEAR FROM transfer_date) != 2025)                         AS outside_2025
FROM d;

-- 9. Column alignment: Visual check: sample rows to confirm columns line up
SELECT postcode, district, property_type, ppd_category
FROM bronze.ppd_raw
WHERE NULLIF(TRIM(postcode), '') IS NOT NULL
LIMIT 5;

-- 10. Category share and median price
SELECT
  ppd_category,
  COUNT(*)                                               AS sales,
  ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)       AS pct,
  COUNTIF(property_type = 'O')                           AS other_type,
  APPROX_QUANTILES(SAFE_CAST(price AS INT64), 2)[OFFSET(1)] AS median_price
FROM bronze.ppd_raw
GROUP BY ppd_category
ORDER BY ppd_category;

-- 11. The most expensive sales (what are the extremes?)
SELECT price, date_of_transfer, property_type, ppd_category, town_city, district
FROM bronze.ppd_raw
ORDER BY SAFE_CAST(price AS INT64) DESC
LIMIT 5;

-- 12. Do the price outliers overlap with category B?
-- Result (21 Dec 2026): over £5m 452 A / 1,739 B; under £10k 8 A / 2,906 B
SELECT
  ppd_category,
  COUNTIF(SAFE_CAST(price AS INT64) > 5000000) AS over_5m,
  COUNTIF(SAFE_CAST(price AS INT64) < 10000)   AS under_10k
FROM bronze.ppd_raw
GROUP BY ppd_category;

-- 13. Rows that look the same: real duplicates or different properties?
-- Result: 4 look-alike rows (same postcode, date, £1) = 4 IDs, 4 different flats. Not duplicates
SELECT postcode, date_of_transfer, price,
       COUNT(*) AS rows_found,
       COUNT(DISTINCT transaction_id) AS distinct_ids,
       COUNT(DISTINCT CONCAT(IFNULL(saon, ''), '|', paon)) AS distinct_addresses
FROM bronze.ppd_raw
WHERE ppd_category = 'A' AND SAFE_CAST(price AS INT64) < 10000
GROUP BY postcode, date_of_transfer, price
HAVING COUNT(*) > 1;

-- 14. January count, checked directly (was first derived from the other months)
-- Result: 69,584
SELECT COUNT(*) AS jan_sales
FROM bronze.ppd_raw
WHERE date_of_transfer LIKE '2025-01%';

-- 15. Tenure and new-build codes
-- Result: only F/L and Y/N; F-N 724,573, F-Y 57,786, L-N 205,580, L-Y 16,424
SELECT duration, old_new, COUNT(*) AS sales
FROM bronze.ppd_raw
GROUP BY duration, old_new
ORDER BY duration, old_new;
