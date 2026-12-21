-- Stamp duty analysis: did the 1 April 2025 change cause the March spike?
-- Hypothesis: stamp duty thresholds fell in England (not Wales) on 1 Apr 2025,
-- so English buyers rushed to complete in March. If true, England should spike
-- in March and drop in April, while Wales (its own property tax) stays steady.
-- Result (20 Dec 2026): England +89% Feb→Mar, −71% Mar→Apr; Wales +21%, −20%.

-- Step 1: check the Welsh county names as they appear in the data
SELECT DISTINCT county
FROM bronze.ppd_raw
ORDER BY county;

-- Step 2: monthly sales, England vs Wales
-- Verified 21 Dec 2026: all 22 names found, 51,118 Welsh sales
WITH sales AS (
  SELECT
    SUBSTR(date_of_transfer, 1, 7) AS month,
    CASE
      WHEN county IN (
        'BLAENAU GWENT','BRIDGEND','CAERPHILLY','CARDIFF','CARMARTHENSHIRE',
        'CEREDIGION','CONWY','DENBIGHSHIRE','FLINTSHIRE','GWYNEDD',
        'ISLE OF ANGLESEY','MERTHYR TYDFIL','MONMOUTHSHIRE','NEATH PORT TALBOT',
        'NEWPORT','PEMBROKESHIRE','POWYS','RHONDDA CYNON TAFF','SWANSEA',
        'THE VALE OF GLAMORGAN','TORFAEN','WREXHAM'
      ) THEN 'Wales'
      ELSE 'England'
    END AS country
  FROM bronze.ppd_raw
  WHERE SUBSTR(date_of_transfer, 1, 7) IN ('2025-02', '2025-03', '2025-04')
)
SELECT
  month,
  COUNTIF(country = 'England') AS england_sales,
  COUNTIF(country = 'Wales')   AS wales_sales,
  COUNT(*)                     AS all_sales
FROM sales
GROUP BY month
ORDER BY month;


