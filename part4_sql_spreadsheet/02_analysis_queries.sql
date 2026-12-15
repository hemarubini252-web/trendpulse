-- TrendPulse Part 4: SQL analysis queries
USE trendpulse;

-- Q1. SELECT, WHERE, ORDER BY, LIMIT: highest-view records (100M+).
SELECT video_id, country, trending_date, views FROM trending_records
WHERE views >= 100000000 ORDER BY views DESC LIMIT 10;

-- Q2. DISTINCT: countries in the dataset.
SELECT DISTINCT country FROM trending_records ORDER BY country;

-- Q3. Aggregate functions and GROUP BY: country summary.
SELECT country, COUNT(*) AS total_records, ROUND(AVG(views),2) AS average_views,
       SUM(likes) AS total_likes FROM trending_records
GROUP BY country ORDER BY average_views DESC;

-- Q4. INNER JOIN + GROUP BY + HAVING: categories with at least 1,000 records.
SELECT c.category_id, c.category_name, COUNT(*) AS total_records, ROUND(AVG(r.views),2) AS average_views
FROM trending_records r INNER JOIN videos v ON r.video_id=v.video_id
INNER JOIN categories c ON v.category_id=c.category_id
GROUP BY c.category_id,c.category_name HAVING COUNT(*)>=1000 ORDER BY total_records DESC;

-- Q5. INNER JOIN: average views by category and country.
SELECT c.category_name,r.country,COUNT(*) AS record_count,ROUND(AVG(r.views),2) AS average_views
FROM trending_records r INNER JOIN videos v ON r.video_id=v.video_id
INNER JOIN categories c ON v.category_id=c.category_id
GROUP BY c.category_name,r.country ORDER BY c.category_name,r.country;

-- Q6. LEFT JOIN: count videos in every category (including zero).
SELECT c.category_id,c.category_name,COUNT(v.video_id) AS video_count
FROM categories c LEFT JOIN videos v ON c.category_id=v.category_id
GROUP BY c.category_id,c.category_name ORDER BY c.category_id;

-- Q7. RIGHT JOIN: same complete category list, categories on right.
SELECT c.category_id,c.category_name,COUNT(v.video_id) AS video_count
FROM videos v RIGHT JOIN categories c ON v.category_id=c.category_id
GROUP BY c.category_id,c.category_name ORDER BY c.category_id;

-- Q8. DISTINCT count: unique videos by country.
SELECT country,COUNT(DISTINCT video_id) AS unique_videos FROM trending_records
GROUP BY country ORDER BY country;

-- Q9. Top 10 videos by average views across all observations.
SELECT v.video_id,v.title,COUNT(r.record_id) AS trending_observations,ROUND(AVG(r.views),2) AS average_views
FROM videos v INNER JOIN trending_records r ON v.video_id=r.video_id
GROUP BY v.video_id,v.title ORDER BY average_views DESC LIMIT 10;

-- Q10. LEFT JOIN: trending observation count for every category.
SELECT c.category_name,COUNT(r.record_id) AS trending_records
FROM categories c LEFT JOIN videos v ON c.category_id=v.category_id
LEFT JOIN trending_records r ON v.video_id=r.video_id
GROUP BY c.category_id,c.category_name ORDER BY trending_records DESC;

-- Final validation: expected counts are 17, 14699, and 46000.
SELECT (SELECT COUNT(*) FROM categories) AS categories_count,
       (SELECT COUNT(*) FROM videos) AS videos_count,
       (SELECT COUNT(*) FROM trending_records) AS records_count;
