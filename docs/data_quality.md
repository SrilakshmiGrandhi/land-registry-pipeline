# Data quality findings: 2025 Price Paid Data

**The 2025 file loaded completely (1,004,363 sales, nothing lost or duplicated). A few values are missing or unusual; each has a rule for how it's handled, and nothing is deleted. March 2025 sales nearly doubled because of a stamp duty deadline.**

| Check | Result | Action |
|---|---|---|
| Row count vs source file | 1,004,363 rows loaded; source file 1,004,363 lines (`wc -l`) | Reconcile on every load |
| Duplicate transaction IDs | None (1,004,363 distinct) | Uniqueness check in silver validation |
| Published vs actual file size | gov.uk says 129 MB; actual ~167 MB | Yearly files grow with late registrations, so profile the real file |
| Months present | All 12 months; March 145,343 (1.74× avg), April 44,769 (0.53× avg) | Genuine: stamp duty change on 1 Apr 2025; kept |
| Category B (non-standard) sales | ~17.2% of sales; property type O appears only in B | Flag; exclude from price trends |
| Prices under £10k / over £5m | 2,914 (0.29%) / 2,191 (0.22%); range £1 to £793m | `is_outlier` flag |
| Missing postcodes | 2,590 (0.26%), all empty strings, 0 true NULLs | Convert '' to NULL; keep and flag |
| Missing street | 16,695 (1.66%) | Optional; keep |
| ID/date formats | All IDs `{…}` (38 chars); all dates `YYYY-MM-DD 00:00` | Strip braces; take the first 10 chars as DATE in silver |
| Dates valid | 0 missing, 0 invalid, 0 outside 2025 | Date is mandatory; quarantine if missing in future loads |
