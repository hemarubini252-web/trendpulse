# TrendPulse – Part 2: NumPy and Pandas (LMS Dataset)

## Project overview
This folder contains the complete Part 2 practical project using the four CSV files supplied in the LMS ZIP.

**Important dataset note:** The LMS-provided `LMS_DATASET_README.md` explicitly says the dataset is synthetic, generated with a fixed seed, and is not real YouTube data. All findings in this project describe only the supplied practice dataset. Do not present them as real-world YouTube trends.

## Folder structure

```text
part2_numpy_pandas/
├── data/
│   ├── USvideos.csv
│   ├── GBvideos.csv
│   ├── INvideos.csv
│   └── categories.csv
├── outputs/
├── trendpulse_part2_numpy_pandas.ipynb
├── README.md
└── LMS_DATASET_README.md
```

## Dataset files

| File | Rows | Columns |
|---|---:|---:|
| USvideos.csv | 16,080 | 16 |
| GBvideos.csv | 15,075 | 16 |
| INvideos.csv | 15,075 | 16 |
| categories.csv | 17 | 2 |

The three country files contain 46,230 rows before cleaning and adding the `country` field.

## Tools
- Python 3
- NumPy
- Pandas
- Jupyter Notebook (VS Code or Jupyter)

Install required libraries if needed:

```bash
python -m pip install numpy pandas jupyter
```

## How to run
1. Keep the notebook beside the `data` and `outputs` folders.
2. Open `trendpulse_part2_numpy_pandas.ipynb` in VS Code or Jupyter.
3. Select a Python 3 kernel.
4. Run the notebook from the first cell to the last cell.
5. The notebook reads the CSVs from the relative `data/` folder and saves analysis CSVs in `outputs/`.

The notebook is designed for local/offline execution after the project folder and CSVs have been downloaded. If running in Google Colab, upload the `data` folder into `/content/` first, then open the notebook from `/content/`.

## Work completed in this notebook
1. Load the US, GB, and IN datasets and concatenate them.
2. Inspect rows, columns, data types, descriptive statistics, and country counts.
3. Identify missing values, exact duplicates, and flagged records.
4. Remove exact duplicate rows and handle missing numeric/text fields.
5. Convert date/time columns and create publication day/hour and `days_to_trend` features.
6. Merge category names from `categories.csv`.
7. Create NumPy arrays and practise indexing, slicing, vectorized calculations, normalization, logarithms, percentile masks, reshaping, and broadcasting.
8. Use Pandas filtering, sorting, `value_counts`, `groupby`, and aggregation.
9. Calculate video trending lifespan and country/category summaries.
10. Create channel-level summaries and merge them with video-level summaries.
11. Check cross-country video overlap.
12. Export cleaned data and summary tables to `outputs/`.

## Data-cleaning decisions
- Remove exact duplicate rows only. A video appearing on multiple trending dates is not automatically a duplicate.
- Fill missing `likes` and `comment_count` with the median of the respective column.
- Fill missing descriptions with `No description`.
- Keep rows flagged by `video_error_or_removed` in the cleaned master dataset, but exclude them from video-level performance summaries.
- Keep genuine zero values for disabled comments or ratings; do not treat them as missing.

The notebook prints the actual counts and data-quality checks when it runs. This README intentionally avoids hard-coding derived statistics that could change if the LMS files are updated.

## Engagement score
The notebook demonstrates a project-defined weighted engagement score:

- Views: 50%
- Likes: 30%
- Comments: 20%

Each measure is min-max normalized before combining. This is an educational metric created for this project, not an official YouTube metric.

## Outputs
After running all cells, the `outputs/` folder will contain:
- `trendpulse_cleaned_lms_dataset.csv`
- `country_summary.csv`
- `category_summary.csv`
- `video_summary.csv`
- `channel_summary.csv`
- `video_channel_summary.csv`

## Source files
`LMS_DATASET_README.md` is included from the supplied LMS ZIP and records the dataset's synthetic nature, intended quirks, schema, and row counts. `data/` contains the four LMS CSV files without modifying their original contents.
