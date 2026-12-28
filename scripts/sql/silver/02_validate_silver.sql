-- Validation: silver.ppd_cleaned (2025 Price Paid Data)
-- Purpose: prove the Silver build lost nothing, changed no values, and applied
-- the cleaning rules from docs/data_quality.md as intended.
-- Run in the BigQuery console with Maximum bytes billed = 10 GB.
-- Each check states its expected value (from the Bronze profiling results)
-- and the result actually returned. More checks will be added as they are run.

-- 1. Is every transaction ID present and unique?
-- COUNT(column) skips NULLs, so if it equals 1,004,363 (the Bronze row count),
-- no row was lost and no ID is NULL.
-- Expected: 1,004,363 / 1,004,363
-- Result (26 Dec 2026): 1,004,363 / 1,004,363
SELECT
  COUNT(transaction_id)           AS non_null_ids,
  COUNT(DISTINCT transaction_id)  AS distinct_ids
FROM silver.ppd_cleaned;

-- 2. Did every price and date convert?
-- SAFE_CAST returns NULL when a conversion fails, and Bronze had no empty
-- prices or dates, so any NULL here means a failed conversion.
-- Expected: 0 / 0, prices £1 to £793,020,000, dates within 2025
-- Result (26 Dec 2026): 0 / 0, £1 to £793,020,000, 2025-01-01 to 2025-12-31
SELECT
  COUNTIF(price IS NULL)             AS failed_prices,
  COUNTIF(date_of_transfer IS NULL)  AS failed_dates,
  MIN(price)                         AS min_price,
  MAX(price)                         AS max_price,
  MIN(date_of_transfer)              AS first_date,
  MAX(date_of_transfer)              AS last_date
FROM silver.ppd_cleaned;

-- 3. Is the outlier flag set on the right number of rows?
-- Expected: 5,105 (2,914 under £10k + 2,191 over £5m)
-- Result (26 Dec 2026): 5,105
SELECT COUNT(*) AS outliers
FROM silver.ppd_cleaned
WHERE is_outlier = TRUE;

-- 4. Did the 2,590 empty postcodes become NULL?
-- Expected: 2,590
-- Result (26 Dec 2026): 2,590
SELECT COUNT(*) AS missing_postcodes
FROM silver.ppd_cleaned
WHERE postcode IS NULL;

-- 5. Did every code get a readable label?
-- The Silver CASE writes 'Unknown' (exact spelling and case) for any unexpected code.
-- Expected: 0 / 0 / 0
-- Result (26 Dec 2026): 0 / 0 / 0
SELECT
  COUNTIF(property_type_desc = 'Unknown')  AS unknown_property_type,
  COUNTIF(duration_desc      = 'Unknown')  AS unknown_tenure,
  COUNTIF(old_new_desc       = 'Unknown')  AS unknown_new_build
FROM silver.ppd_cleaned;

-- 6. Monthly totals in Silver
-- Expected: the same 12 monthly totals as Bronze profiling (query 1 and 14)
-- Result (26 Dec 2026): all 12 months matched Bronze when compared by hand;
-- Jan 69,584 · Feb 78,107 · Mar 145,343 · Apr 44,769 · May 66,352 · Jun 79,352
-- Jul 84,389 · Aug 86,157 · Sep 83,830 · Oct 96,818 · Nov 85,314 · Dec 84,348
-- Total 1,004,363
SELECT
  DATE_TRUNC(date_of_transfer, MONTH)  AS month,
  COUNT(*)                             AS sales
FROM silver.ppd_cleaned
GROUP BY month
ORDER BY month;

-- 7. Did any empty strings survive in the address columns?
-- NULLIF(TRIM(x), '') should have turned every '' into NULL.
-- Expected: 0 in every column
-- Result (28 Dec 2026): 0 in all 8 columns
SELECT
  COUNTIF(postcode  = '')  AS empty_postcode,
  COUNTIF(paon      = '')  AS empty_paon,
  COUNTIF(saon      = '')  AS empty_saon,
  COUNTIF(street    = '')  AS empty_street,
  COUNTIF(locality  = '')  AS empty_locality,
  COUNTIF(town_city = '')  AS empty_town_city,
  COUNTIF(district  = '')  AS empty_district,
  COUNTIF(county    = '')  AS empty_county
FROM silver.ppd_cleaned;

-- 8. Are there postcodes made only of spaces?
-- TRIM removes spaces first, so this also catches values like '   '.
-- Expected: 0
-- Result (28 Dec 2026): 0
SELECT COUNTIF(TRIM(postcode) = '') AS blank_postcodes
FROM silver.ppd_cleaned;

-- 9. Does every property type code map to exactly one label?
-- Expected: 5 rows, one label per code; totals add up to 1,004,363
-- Result (28 Dec 2026): S Semi-detached 277,137 · T Terraced 273,697
-- D Detached 233,922 · F Flat/Maisonette 166,607 · O Other 53,000
-- Total 1,004,363; T and F match Bronze category A + B exactly
SELECT
  property_type,
  property_type_desc,
  COUNT(*) AS sales
FROM silver.ppd_cleaned
GROUP BY property_type, property_type_desc
ORDER BY sales DESC;
