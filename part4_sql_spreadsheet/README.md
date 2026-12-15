# TrendPulse – Part 4: SQL and Spreadsheet Analysis

## Overview
Part 4 normalizes the cleaned LMS training dataset into relational CSV tables, defines a MySQL schema, demonstrates SQL querying (filtering, sorting, aggregation, joins, grouping and HAVING), and presents spreadsheet analysis with charts.

> **Dataset note:** The LMS dataset is synthetic YouTube-style training data. Results are for learning and are not real-world YouTube statistics.

## Dataset and validation
| File | Rows | Purpose |
|---|---:|---|
| `data/categories.csv` | 17 | Category lookup |
| `data/videos.csv` | 14,699 | One row per unique video |
| `data/trending_records.csv` | 46,000 | One row per video, country and trending date |

Country observations: GB: 15,000, IN: 15,000, US: 16,000. Date range: 2017-11-14 to 2018-02-01.

Validation results:
- Missing values: 0 across all three CSVs.
- Duplicate video IDs: 0.
- Duplicate `(video_id, country, trending_date)` keys: 0.
- Videos with unknown category IDs: 0.
- Trending records with unknown video IDs: 0.

## Folder contents
- `01_create_schema.sql` – creates the `trendpulse` database and three relational tables.
- `02_analysis_queries.sql` – ten SQL analysis queries plus row-count validation.
- `03_load_csv_templates.sql` – import guidance and validation count queries.
- `prepare_part4_data.py` – regenerates the normalized CSVs from Part 2 outputs when the complete repository is present.
- `TrendPulse_Part4_Analysis.xlsx` – KPI summary, country/category charts, top videos, source tables and SQL result tabs.
- `data/` – the three CSV files.
- `outputs/` – CSV snapshots for the ten SQL query results.

## MySQL Workbench setup (recommended import method)
The earlier `LOAD DATA LOCAL INFILE` attempt produced MySQL Error 2068. Use the Workbench wizard instead; it does not require enabling `LOCAL INFILE`.

1. Open MySQL Workbench and connect to your local MySQL80 server.
2. Open and execute `01_create_schema.sql`. It creates/selects database `trendpulse`.
3. In the SCHEMAS panel, refresh and expand `trendpulse` → Tables.
4. Right-click `categories` → **Table Data Import Wizard**. Select `data/categories.csv`, confirm the header and comma delimiter, map the two columns, and import.
5. Repeat for `videos.csv` → `videos` (five columns).
6. Repeat for `trending_records.csv` → `trending_records` (seven columns).
7. Import in this order because the foreign keys link videos to categories and trending records to videos.
8. Run `02_analysis_queries.sql`.

Expected row counts:
```sql
SELECT COUNT(*) FROM categories;         -- 17
SELECT COUNT(*) FROM videos;             -- 14699
SELECT COUNT(*) FROM trending_records;   -- 46000
```

If the wizard asks whether to create a new table, choose the existing table because the schema was created in step 2. Confirm the column mapping before import.

## SQL topics covered
1. `SELECT`, `WHERE`, `ORDER BY`, `LIMIT` – top high-view observations.
2. `DISTINCT` – countries represented.
3. `COUNT`, `AVG`, `SUM`, `GROUP BY` – country summary.
4. `INNER JOIN`, `GROUP BY`, `HAVING` – categories with at least 1,000 records.
5. `INNER JOIN` – average views by category and country.
6. `LEFT JOIN` – all categories and their video counts.
7. `RIGHT JOIN` – all categories retained from the right table.
8. `COUNT(DISTINCT ...)` – unique videos by country.
9. Video-level average views and top 10 videos.
10. `LEFT JOIN` – trending observation counts by category.

## Excel workbook
Open `TrendPulse_Part4_Analysis.xlsx`. It includes KPI Summary, Country Analysis and Category Analysis charts, Top Videos, all three source tables, ten query-result tabs, and a Workbook Guide. The SQL result tabs are precomputed from the included CSVs so the workbook is useful before MySQL import; execute the SQL script to reproduce them in MySQL.

## Reproducibility
From this folder, run `python prepare_part4_data.py` only when the Part 2 cleaned master and category lookup files are present at the documented relative paths. The CSVs included here are already prepared and validated.
