# Data quality findings: 2025 Price Paid Data

**The 2025 file loaded completely (1,004,363 sales, nothing lost or duplicated). A few values are missing or unusual; each has a rule for handling them, and nothing is deleted. March 2025 sales nearly doubled because buyers in England rushed to complete before the stamp duty change on 1 April 2025; Wales, which has its own property tax, shows no such spike.**

| Check | Result | Action |
|---|---|---|
| Row count vs source file | 1,004,363 rows loaded; source file 1,004,363 lines (`wc -l`) | Reconcile on every load |
| Duplicate transaction IDs | None (1,004,363 distinct) | Uniqueness check in silver validation |
| Published vs actual file size | gov.uk says 129 MB; actual ~167 MB | Yearly files grow with late registrations, so profile the real file |
| Months present | All 12 months; March 145,343 (1.74× avg), April 44,769 (0.53× avg) | Explained by the stamp duty threshold change on 1 Apr 2025: England +89% Feb→Mar and −71% Mar→Apr; Wales (own property tax, 51,118 sales across all 22 counties, list verified) +21% / −20%. See `scripts/sql/analysis/stamp_duty_england_vs_wales.sql`. Kept, not an error |
| Category B (non-standard) sales | 172,842 (17.2%); property type O only in B (53,000); median ~£212,500 vs ~£299,950 for A | Keep the rows, mark them `is_standard_sale = FALSE`, and leave them out of typical house price calculations: they include very large commercial deals and lower-priced sales such as repossessions |
| Prices under £10k / over £5m | 2,914 (0.29%) / 2,191 (0.22%); range £1 to £793m | `is_outlier = TRUE`; kept |
| Outliers vs category | Over £5m: 452 in A, 1,739 in B. Under £10k: 8 in A, 2,906 in B. 91% of extreme prices are already category B | The category flag removes most extremes; `is_outlier` catches the remaining 460 category A rows. Use median, not average, for price trends |
| Category A under £10k | 8 rows, £1 to £8,000. 4 are separate flats in one building in SW18, each transferred for £1 on the same day. Not duplicates: different flat numbers and IDs | Not real market prices; `is_outlier = TRUE`; left out of price trends |
| Highest prices | Top 5 are all category B, type O (commercial or bulk deals), 4 of 5 in London; max £793,020,000 (City of Westminster, Sep 2025) | Not an error; kept, flagged by `is_outlier` and left out of trends by `is_standard_sale` |
| Missing postcodes | 2,590 (0.26%), all empty strings, 0 true NULLs | Convert '' to NULL; keep the row; flag with `is_missing_postcode` |
| Missing street | 16,695 (1.66%) | Optional field; convert '' to NULL; keep |
| ID/date formats | All IDs `{…}` (38 chars); all dates `YYYY-MM-DD 00:00` | Strip braces; take the first 10 chars as DATE in silver |
| Dates valid | 0 missing, 0 invalid, 0 outside 2025 | Date is mandatory; missing or unparseable dates go to a quarantine table (planned for monthly loads) |
| Column alignment | Sample rows checked: postcode, town and district line up (e.g. AL1 → ST ALBANS) | Load is aligned; no column shift from commas in addresses |
| Record status | All 1,004,363 rows = 'A' (column present in yearly file) | Keep; needed for monthly A/C/D change loads |
