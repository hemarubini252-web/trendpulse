"""Prepare the normalized Part 4 CSV tables from the Part 2 cleaned dataset.

Run from this folder:
    python prepare_part4_data.py

Requires:
    python -m pip install pandas
"""
from pathlib import Path
import pandas as pd

HERE = Path(__file__).resolve().parent
SOURCE_CLEANED = HERE.parent / "part2_numpy_pandas" / "outputs" / "trendpulse_cleaned_lms_dataset.csv"
SOURCE_CATEGORIES = HERE.parent / "part2_numpy_pandas" / "data" / "categories.csv"
DATA = HERE / "data"
DATA.mkdir(exist_ok=True)

clean = pd.read_csv(SOURCE_CLEANED)
categories = pd.read_csv(SOURCE_CATEGORIES)

videos = clean[["video_id", "title", "channel_title", "category_id", "publish_time"]].drop_duplicates("video_id")
videos["publish_time"] = pd.to_datetime(videos["publish_time"], utc=True).dt.strftime("%Y-%m-%d %H:%M:%S")
videos = videos.sort_values("video_id").reset_index(drop=True)

trending_records = clean[
    ["video_id", "country", "trending_date", "views", "likes", "dislikes", "comment_count"]
].copy()
for column in ["likes", "comment_count"]:
    trending_records[column] = trending_records[column].round().astype("int64")
trending_records = trending_records.sort_values(
    ["country", "trending_date", "video_id"]
).reset_index(drop=True)

categories = categories[["category_id", "category_name"]].sort_values("category_id")

categories.to_csv(DATA / "categories.csv", index=False)
videos.to_csv(DATA / "videos.csv", index=False)
trending_records.to_csv(DATA / "trending_records.csv", index=False)

print("Categories:", len(categories))
print("Videos:", len(videos))
print("Trending records:", len(trending_records))
print("Duplicate video-country-date keys:",
      trending_records.duplicated(["video_id", "country", "trending_date"]).sum())
