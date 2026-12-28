-- Silver: cleaned, typed, and flagged. Rules come from docs/data_quality.md.
-- Bronze is never changed; this table can be rebuilt from it at any time.
-- Partitioned by month and clustered by location and property type,
-- designed for growth when more years of data are loaded.
CREATE OR REPLACE TABLE `silver.ppd_cleaned`
PARTITION BY DATE_TRUNC(date_of_transfer, MONTH)
CLUSTER BY county, district, property_type AS
SELECT
  -- IDs: remove the {braces}
  NULLIF(TRIM(TRIM(transaction_id), '{}'), '')               AS transaction_id,

  -- Types: text to number and date
  SAFE_CAST(price AS INT64)                                  AS price,
  SAFE_CAST(SUBSTR(TRIM(date_of_transfer), 1, 10) AS DATE)   AS date_of_transfer,

  -- Codes, plus readable labels
  property_type,
  CASE property_type
    WHEN 'D' THEN 'Detached'      WHEN 'S' THEN 'Semi-detached'
    WHEN 'T' THEN 'Terraced'      WHEN 'F' THEN 'Flat/Maisonette'
    WHEN 'O' THEN 'Other'         ELSE 'Unknown'
  END                                                        AS property_type_desc,
  duration,
  CASE duration
    WHEN 'F' THEN 'Freehold'      WHEN 'L' THEN 'Leasehold'
    ELSE 'Unknown'
  END                                                        AS duration_desc,
  old_new,
  CASE old_new
    WHEN 'Y' THEN 'New build'     WHEN 'N' THEN 'Established'
    ELSE 'Unknown'
  END                                                        AS old_new_desc,
  ppd_category, record_status,

  -- Address: trim, and turn '' into NULL
  NULLIF(UPPER(TRIM(postcode)), '')   AS postcode,
  NULLIF(TRIM(paon), '')              AS paon,
  NULLIF(TRIM(saon), '')              AS saon,
  NULLIF(TRIM(street), '')            AS street,
  NULLIF(TRIM(locality), '')          AS locality,
  NULLIF(TRIM(town_city), '')         AS town_city,
  NULLIF(TRIM(district), '')          AS district,
  NULLIF(TRIM(county), '')            AS county,

  -- Flags (nothing deleted)
  ppd_category = 'A'                                         AS is_standard_sale,
  SAFE_CAST(price AS INT64) < 10000
    OR SAFE_CAST(price AS INT64) > 5000000                   AS is_outlier,
  NULLIF(TRIM(postcode), '') IS NULL                         AS is_missing_postcode,

  -- Lineage: where and when each row came from
  'pp-2025.csv'                                              AS source_file,
  CURRENT_TIMESTAMP()                                        AS loaded_at
FROM `bronze.ppd_raw`;
