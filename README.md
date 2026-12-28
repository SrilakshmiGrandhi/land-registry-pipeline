# land-registry-pipeline
A zero-cost Google Cloud data pipeline that ingests a year of UK property sales from HM Land Registry, lands the raw file, loads it into BigQuery, profiles its quality, and builds a clean, validated table ready for analysis.

Srilakshmi Grandhi built this as a hands-on data engineering portfolio project.

## Architecture

```
HM Land Registry CSV
   → Cloud Storage (raw/ppd/yearly/year=2025/)      original file, never edited
   → BigQuery bronze.ppd_raw                        exact copy, every column as text
   → BigQuery silver.ppd_cleaned                    typed, cleaned, labelled, flagged
   → BigQuery gold (planned)                        star schema for reporting
   → Power BI (planned)
```

## Repository layout

``` 
docs/
  data_quality.md                 profiling findings and how each is handled
  data_dictionary.md              what every column means
  design_decisions.md             choices made, and why
scripts/
  01_setup.sh                     one-time setup, raw landing and bronze load
  sql/
    profiling/profile_bronze.sql  15 data quality checks on bronze
    analysis/stamp_duty_england_vs_wales.sql
    silver/01_create_ppd_cleaned.sql   builds the silver table
    silver/02_validate_silver.sql      checks silver against bronze
```
