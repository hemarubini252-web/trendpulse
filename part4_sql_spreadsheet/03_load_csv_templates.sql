-- CSV import guide for TrendPulse Part 4
-- IMPORTANT: Use MySQL Workbench Table Data Import Wizard.
-- This avoids the LOCAL INFILE / Error 2068 restriction encountered earlier.
-- First run 01_create_schema.sql. Then import the files in this order:
-- 1) data/categories.csv         -> trendpulse.categories
-- 2) data/videos.csv             -> trendpulse.videos
-- 3) data/trending_records.csv   -> trendpulse.trending_records
-- In each wizard, select CSV, confirm comma delimiter and header row,
-- and map columns to the existing table columns in the same order.
-- Do not run LOAD DATA LOCAL INFILE unless you intentionally enable it.

USE trendpulse;
SELECT COUNT(*) AS categories_count FROM categories;
SELECT COUNT(*) AS videos_count FROM videos;
SELECT COUNT(*) AS trending_records_count FROM trending_records;
