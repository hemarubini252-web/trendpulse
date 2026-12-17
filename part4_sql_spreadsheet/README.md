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


## SQL query text, outputs and descriptions

The following query text is reproduced from `02_analysis_queries.sql`. The tables show the corresponding prepared CSV output snapshots stored in `outputs/`. These outputs are based on the included cleaned CSV dataset; run the SQL queries in MySQL to reproduce them.


### Q1 – Highest-view records (100M+)

**Query**

```sql
SELECT video_id, country, trending_date, views
FROM trending_records
WHERE views >= 100000000
ORDER BY views DESC
LIMIT 10;
```

**Description**

Returns the ten individual trending observations with at least 100 million views, sorted from highest to lowest view count.

**Text output**


| video_id    | country   | trending_date   |     views |
|:------------|:----------|:----------------|----------:|
| RdqSDDng84n | GB        | 2018-01-05      | 360760164 |
| QYwpwP6y0Eb | GB        | 2018-01-27      | 343297002 |
| RdqSDDng84n | GB        | 2018-01-04      | 286714357 |
| QYwpwP6y0Eb | GB        | 2018-01-26      | 282812154 |
| WQEWsMmimzZ | GB        | 2017-12-24      | 255362869 |
| RdqSDDng84n | GB        | 2018-01-03      | 236275528 |
| QYwpwP6y0Eb | GB        | 2018-01-25      | 230704137 |
| RdqSDDng84n | GB        | 2018-01-02      | 210747294 |
| WQEWsMmimzZ | GB        | 2017-12-23      | 200444300 |
| QYwpwP6y0Eb | GB        | 2018-01-24      | 181785943 |



### Q2 – Distinct countries

**Query**

```sql
SELECT DISTINCT country
FROM trending_records
ORDER BY country;
```

**Description**

Lists each country code represented in the trending records once, in alphabetical order.

**Text output**


| country   |
|:----------|
| GB        |
| IN        |
| US        |



### Q3 – Country summary

**Query**

```sql
SELECT country, COUNT(*) AS total_records,
       ROUND(AVG(views),2) AS average_views,
       SUM(likes) AS total_likes
FROM trending_records
GROUP BY country
ORDER BY average_views DESC;
```

**Description**

Groups records by country and reports the number of records, average views and total likes. GB has the highest average views in this dataset.

**Text output**


| country   |   total_records |    average_views |   total_likes |
|:----------|----------------:|-----------------:|--------------:|
| GB        |           15000 |      1.58404e+06 |     978783223 |
| US        |           16000 |      1.0139e+06  |     632847280 |
| IN        |           15000 | 952101           |     497072856 |



### Q4 – Categories with at least 1,000 records

**Query**

```sql
SELECT c.category_id, c.category_name,
       COUNT(*) AS total_records,
       ROUND(AVG(r.views),2) AS average_views
FROM trending_records r
INNER JOIN videos v ON r.video_id = v.video_id
INNER JOIN categories c ON v.category_id = c.category_id
GROUP BY c.category_id, c.category_name
HAVING COUNT(*) >= 1000
ORDER BY total_records DESC;
```

**Description**

Joins trending records to videos and categories, then keeps categories with at least 1,000 observations. Twelve categories meet this threshold.

**Text output**


|   category_id | category_name        |   total_records |    average_views |
|--------------:|:---------------------|----------------:|-----------------:|
|            24 | Entertainment        |           12270 | 901026           |
|            10 | Music                |           10310 |      3.19095e+06 |
|            22 | People & Blogs       |            3804 | 551234           |
|            23 | Comedy               |            3258 | 603476           |
|            25 | News & Politics      |            2422 | 283795           |
|             1 | Film & Animation     |            2297 | 577974           |
|            20 | Gaming               |            2057 | 509665           |
|            17 | Sports               |            1921 | 374978           |
|            26 | Howto & Style        |            1825 | 299685           |
|            27 | Education            |            1645 | 362716           |
|            28 | Science & Technology |            1562 | 356350           |
|             2 | Autos & Vehicles     |            1007 | 279693           |



### Q5 – Average views by category and country

**Query**

```sql
SELECT c.category_name, r.country,
       COUNT(*) AS record_count,
       ROUND(AVG(r.views),2) AS average_views
FROM trending_records r
INNER JOIN videos v ON r.video_id = v.video_id
INNER JOIN categories c ON v.category_id = c.category_id
GROUP BY c.category_name, r.country
ORDER BY c.category_name, r.country;
```

**Description**

Combines the three tables to compare record counts and average views for each category-country pair. The output contains 42 pairs.

**Text output**


| category_name        | country   |   record_count |    average_views |
|:---------------------|:----------|---------------:|-----------------:|
| Autos & Vehicles     | GB        |            345 | 222282           |
| Autos & Vehicles     | IN        |            259 | 329029           |
| Autos & Vehicles     | US        |            403 | 297133           |
| Comedy               | GB        |            937 | 504615           |
| Comedy               | IN        |            962 | 722129           |
| Comedy               | US        |           1359 | 587646           |
| Education            | GB        |            467 | 257606           |
| Education            | IN        |            619 | 489267           |
| Education            | US        |            559 | 310393           |
| Entertainment        | GB        |           2826 | 817484           |
| Entertainment        | IN        |           5093 | 964960           |
| Entertainment        | US        |           4351 | 880449           |
| Film & Animation     | GB        |            710 | 797980           |
| Film & Animation     | IN        |            768 | 551917           |
| Film & Animation     | US        |            819 | 411683           |
| Gaming               | GB        |            603 | 495367           |
| Gaming               | IN        |            655 | 578476           |
| Gaming               | US        |            799 | 464046           |
| Howto & Style        | GB        |            586 | 218319           |
| Howto & Style        | IN        |            530 | 371383           |
| Howto & Style        | US        |            709 | 313338           |
| Music                | GB        |           4990 |      3.7287e+06  |
| Music                | IN        |           2281 |      2.44918e+06 |
| Music                | US        |           3039 |      2.86473e+06 |
| News & Politics      | GB        |            533 | 233976           |
| News & Politics      | IN        |           1138 | 345884           |
| News & Politics      | US        |            751 | 225068           |
| People & Blogs       | GB        |           1292 | 438151           |
| People & Blogs       | IN        |           1093 | 561931           |
| People & Blogs       | US        |           1419 | 645957           |
| Pets & Animals       | GB        |            309 | 275088           |
| Pets & Animals       | IN        |            286 | 385025           |
| Pets & Animals       | US        |            318 | 390569           |
| Science & Technology | GB        |            469 | 332917           |
| Science & Technology | IN        |            543 | 395371           |
| Science & Technology | US        |            550 | 337809           |
| Sports               | GB        |            676 | 284495           |
| Sports               | IN        |            583 | 535206           |
| Sports               | US        |            662 | 326267           |
| Travel & Events      | GB        |            257 | 221496           |
| Travel & Events      | IN        |            190 | 281037           |
| Travel & Events      | US        |            262 | 198943           |



### Q6 – Video count in every category (LEFT JOIN)

**Query**

```sql
SELECT c.category_id, c.category_name,
       COUNT(v.video_id) AS video_count
FROM categories c
LEFT JOIN videos v ON c.category_id = v.category_id
GROUP BY c.category_id, c.category_name
ORDER BY c.category_id;
```

**Description**

Starts with the complete category list and counts matching videos. Categories without videos remain visible with a count of zero.

**Text output**


|   category_id | category_name         |   video_count |
|--------------:|:----------------------|--------------:|
|             1 | Film & Animation      |           829 |
|             2 | Autos & Vehicles      |           415 |
|            10 | Music                 |          1883 |
|            15 | Pets & Animals        |           395 |
|            17 | Sports                |           797 |
|            19 | Travel & Events       |           328 |
|            20 | Gaming                |           767 |
|            22 | People & Blogs        |          1331 |
|            23 | Comedy                |          1129 |
|            24 | Entertainment         |          3387 |
|            25 | News & Politics       |          1381 |
|            26 | Howto & Style         |           743 |
|            27 | Education             |           654 |
|            28 | Science & Technology  |           660 |
|            29 | Nonprofits & Activism |             0 |
|            30 | Movies                |             0 |
|            43 | Shows                 |             0 |



### Q7 – Video count in every category (RIGHT JOIN)

**Query**

```sql
SELECT c.category_id, c.category_name,
       COUNT(v.video_id) AS video_count
FROM videos v
RIGHT JOIN categories c ON v.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY c.category_id;
```

**Description**

Uses a RIGHT JOIN to retain every category from the right-hand categories table. Its result matches Q6.

**Text output**


|   category_id | category_name         |   video_count |
|--------------:|:----------------------|--------------:|
|             1 | Film & Animation      |           829 |
|             2 | Autos & Vehicles      |           415 |
|            10 | Music                 |          1883 |
|            15 | Pets & Animals        |           395 |
|            17 | Sports                |           797 |
|            19 | Travel & Events       |           328 |
|            20 | Gaming                |           767 |
|            22 | People & Blogs        |          1331 |
|            23 | Comedy                |          1129 |
|            24 | Entertainment         |          3387 |
|            25 | News & Politics       |          1381 |
|            26 | Howto & Style         |           743 |
|            27 | Education             |           654 |
|            28 | Science & Technology  |           660 |
|            29 | Nonprofits & Activism |             0 |
|            30 | Movies                |             0 |
|            43 | Shows                 |             0 |



### Q8 – Unique videos by country

**Query**

```sql
SELECT country,
       COUNT(DISTINCT video_id) AS unique_videos
FROM trending_records
GROUP BY country
ORDER BY country;
```

**Description**

Counts distinct video IDs in each country's trending records. A video is counted once per country even if it has multiple trending observations.

**Text output**


| country   |   unique_videos |
|:----------|----------------:|
| GB        |            4113 |
| IN        |            5878 |
| US        |            5068 |



### Q9 – Top 10 videos by average views

**Query**

```sql
SELECT v.video_id, v.title,
       COUNT(r.record_id) AS trending_observations,
       ROUND(AVG(r.views),2) AS average_views
FROM videos v
INNER JOIN trending_records r ON v.video_id = r.video_id
GROUP BY v.video_id, v.title
ORDER BY average_views DESC
LIMIT 10;
```

**Description**

Calculates the average views across all trending observations for each video and returns the ten highest averages.

**Text output**


| video_id    |   trending_observations |   average_views | title                                              |
|:------------|------------------------:|----------------:|:---------------------------------------------------|
| RdqSDDng84n |                      25 |     8.11051e+07 | Lena Ortiz - Monsoon (Live)                        |
| QYwpwP6y0Eb |                      24 |     7.90952e+07 | The Hollow Pines - Phones (Official Video) WATCH   |
| WQEWsMmimzZ |                      23 |     5.92642e+07 | Rook & Vale - Phones (Official Video) WATCH        |
| HPG-bd_JLxn |                      15 |     4.59952e+07 | Lena Ortiz - Guitar (Official Video)!              |
| dzWtPHKYhEl |                      20 |     4.57396e+07 | Rook & Vale - Guitar (Live)                        |
| mg7RQCPzsZ9 |                      19 |     3.65057e+07 | The Hollow Pines - Cricket (Official Video) FINALE |
| yd4LMLxXzWE |                      20 |     3.34154e+07 | Rook & Vale - Football (Lyric Video)               |
| MrETjy1IG4Y |                       2 |     3.19948e+07 | Surprising Paris Recipe?!                          |
| Mebg9aJZ3Jv |                       4 |     2.92178e+07 | Echo District - Election (Official Video)!         |
| 0ODwwC_ogRW |                      19 |     2.81811e+07 | Surprising Election Highlights                     |



### Q10 – Trending observation count for every category

**Query**

```sql
SELECT c.category_name,
       COUNT(r.record_id) AS trending_records
FROM categories c
LEFT JOIN videos v ON c.category_id = v.category_id
LEFT JOIN trending_records r ON v.video_id = r.video_id
GROUP BY c.category_id, c.category_name
ORDER BY trending_records DESC;
```

**Description**

Uses LEFT JOINs to retain every category and count its linked trending observations, including categories with zero records.

**Text output**


|   category_id | category_name         |   trending_records |
|--------------:|:----------------------|-------------------:|
|            24 | Entertainment         |              12270 |
|            10 | Music                 |              10310 |
|            22 | People & Blogs        |               3804 |
|            23 | Comedy                |               3258 |
|            25 | News & Politics       |               2422 |
|             1 | Film & Animation      |               2297 |
|            20 | Gaming                |               2057 |
|            17 | Sports                |               1921 |
|            26 | Howto & Style         |               1825 |
|            27 | Education             |               1645 |
|            28 | Science & Technology  |               1562 |
|             2 | Autos & Vehicles      |               1007 |
|            15 | Pets & Animals        |                913 |
|            19 | Travel & Events       |                709 |
|            29 | Nonprofits & Activism |                  0 |
|            30 | Movies                |                  0 |
|            43 | Shows                 |                  0 |



### Final row-count validation

The SQL script ends with a validation query that returns the row counts in the three tables:

```sql
SELECT (SELECT COUNT(*) FROM categories) AS categories_count,
       (SELECT COUNT(*) FROM videos) AS videos_count,
       (SELECT COUNT(*) FROM trending_records) AS records_count;
```

Expected counts from the prepared CSV files are: `categories_count = 17`, `videos_count = 14699`, and `records_count = 46000`. These are expected dataset counts; confirm the same values after importing the CSVs into MySQL.


