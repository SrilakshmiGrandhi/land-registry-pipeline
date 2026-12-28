# Data dictionary: Price Paid Data

Column meanings follow HM Land Registry's Price Paid Data guidance. Values and counts are from the 2025 yearly file (1,004,363 rows).

## Source columns (bronze.ppd_raw, all loaded as STRING)

| Column | Meaning | Example / values | Silver type and handling |
|---|---|---|---|
| transaction_id | Unique reference for each sale | `{4C1B…7D}` (38 characters, in braces) | STRING, braces removed |
| price | Sale price stated on the transfer deed, in pounds | `285000` | INT64 |
| date_of_transfer | Date the sale completed | `2025-03-14 00:00` | DATE (first 10 characters) |
| postcode | Postcode of the property | `AL1 1AJ`; 2,590 empty | Uppercased, trimmed, '' → NULL |
| property_type | Type of property | D Detached, S Semi-detached, T Terraced, F Flat/Maisonette, O Other | Code kept, plus `property_type_desc` |
| old_new | Whether the property was newly built | Y New build, N Established | Code kept, plus `old_new_desc` |
| duration | Tenure | F Freehold, L Leasehold (leases of 7 years or less are not recorded) | Code kept, plus `duration_desc` |
| paon | Primary addressable object name: usually the house number or name | `80` | Trimmed, '' → NULL |
| saon | Secondary addressable object name: usually the flat number | `FLAT 2` | Trimmed, '' → NULL |
| street | Street name | 16,695 empty | Trimmed, '' → NULL |
| locality | Locality | | Trimmed, '' → NULL |
| town_city | Town or city | `ST ALBANS` | Trimmed, '' → NULL |
| district | Local authority district | `CITY OF WESTMINSTER` | Trimmed, '' → NULL |
| county | County | `THE VALE OF GLAMORGAN` | Trimmed, '' → NULL |
| ppd_category | A = standard price paid (a sale at full market value to an individual); B = additional price paid (e.g. repossessions, buy-to-let purchases, transfers to companies) | A 82.8%, B 17.2% | Kept, plus `is_standard_sale` |
| record_status | A = added, C = changed, D = deleted. Used by the monthly change file; every row in the yearly file is A | All `A` | Kept for monthly change loads |

## Columns added in Silver (silver.ppd_cleaned)

| Column | Meaning |
|---|---|
| property_type_desc | Readable label for property_type; 'Unknown' if an unexpected code arrives |
| duration_desc | Readable label for duration (Freehold / Leasehold) |
| old_new_desc | Readable label for old_new (New build / Established) |
| is_standard_sale | TRUE for category A sales. Typical house price figures use only these rows |
| is_outlier | TRUE when the price is under £10,000 or over £5,000,000. Unusual, not necessarily wrong |
| is_missing_postcode | TRUE when the source postcode was empty |
| source_file | Name of the file the row came from (lineage) |
| loaded_at | When the row was written to Silver (lineage) |

Contains HM Land Registry data © Crown copyright and database right 2021. This data is licensed under the Open Government Licence v3.0.
