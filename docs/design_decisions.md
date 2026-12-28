# Design decisions

Choices made in this project, and the reasons for them.

| Decision | Reason |
|---|---|
| Region `us-central1`, not London | The Cloud Storage Always Free tier only covers us-east1, us-west1 and us-central1, and the bucket and BigQuery datasets must be in the same region for loads |
| 2025 full year rather than 2026 | The 2026 file was incomplete, and the latest months are always under-reported because registrations arrive late |
| Keep the original file in Cloud Storage | Every table can be rebuilt from it if a cleaning rule turns out to be wrong |
| Bronze loads every column as STRING | A malformed value can't make the load fail; type problems are handled in Silver instead of losing the whole file |
| `--replace` on the Bronze load and `CREATE OR REPLACE` for Silver | Re-running a step gives the same result instead of duplicating data (idempotent) |
| Profile before cleaning | Each cleaning rule is based on evidence from the data, recorded in docs/data_quality.md |
| Flag unusual rows instead of deleting them | Nothing is lost; the reporting layer decides what to include (`is_standard_sale`, `is_outlier`, `is_missing_postcode`) |
| Median, not average, for price trends | A few very large commercial deals (up to £793m) distort the average; the median is barely affected |
| Category B sales left out of typical price figures | They include both very large commercial deals and lower-priced sales such as repossessions, so they distort prices in both directions |
| Readable labels kept in Silver, beside the codes | Simple for reporting now; at larger scale these would move into dimension tables in Gold |
| Silver partitioned by month, clustered by county, district and property type | Designed for growth: at one year the saving is small, but with the full history most queries filter by date and location |
| Lineage columns (`source_file`, `loaded_at`) | Each row can be traced to the file and load it came from |
| Plain BigQuery SQL, no dbt yet | Keeps the first version simple and free of extra tools; a transformation framework can be added once the core pipeline works |
| No service account key files | Blocked by the organisation's security policy; local work uses Cloud Shell's own credentials |
| Per-query byte cap instead of a project quota | The daily query quota can't be changed on the free trial, and BigQuery isn't eligible for spend caps |
| Short table names (`silver.ppd_cleaned`) in SQL | The SQL runs in whichever project is selected, so the code isn't tied to one project ID |
