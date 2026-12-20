# Data quality findings: 2025 Price Paid Data

| Check | Result | Action |
| Row count vs source file | 1,004,363 rows loaded; source: [wc -l result] | Reconcile on every load |
| Duplicate transaction IDs | None (1,004,363 distinct) | `unique` test in dbt |
| Published vs actual file size | gov.uk says 129 MB; actual ~167 MB | Yearly files grow with late registrations, so profile the real file |
| Months present | [from query Rows per month] | |
| Category B (non-standard) sales | [from query Category/status/property type split] | Flag; exclude from price trends |
| Prices under £10k / over £5m | [from query Price range and outliers] | `is_outlier` flag |
| Missing postcodes | [from query Missing values] | Keep, flag |
| ID/date formats | [from query Format check (IDs in braces? date format?)] | Strip braces; parse date in silver |
