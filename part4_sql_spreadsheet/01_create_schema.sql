-- TrendPulse Part 4: MySQL schema
-- Run first in MySQL Workbench. Database name standardized to trendpulse.
CREATE DATABASE IF NOT EXISTS trendpulse;
USE trendpulse;

CREATE TABLE IF NOT EXISTS categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS videos (
    video_id VARCHAR(32) PRIMARY KEY,
    title TEXT NOT NULL,
    channel_title VARCHAR(255) NOT NULL,
    category_id INT NOT NULL,
    publish_time DATETIME NOT NULL,
    CONSTRAINT fk_videos_category FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
);

CREATE TABLE IF NOT EXISTS trending_records (
    record_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    video_id VARCHAR(32) NOT NULL,
    country CHAR(2) NOT NULL,
    trending_date DATE NOT NULL,
    views BIGINT NOT NULL,
    likes BIGINT NOT NULL,
    dislikes BIGINT NOT NULL,
    comment_count BIGINT NOT NULL,
    CONSTRAINT fk_records_video FOREIGN KEY (video_id)
        REFERENCES videos(video_id),
    CONSTRAINT uq_video_country_date UNIQUE (video_id, country, trending_date)
);

-- Import CSVs in this order: categories, videos, trending_records.
