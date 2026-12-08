# TrendPulse – Part 3: Data Visualization and Exploratory Data Analysis

## Overview
Part 3 explores the LMS-provided YouTube-style training dataset using Pandas, NumPy, Matplotlib, and Plotly.

**Dataset note:** The LMS README explicitly states that the data is synthetic, generated with a fixed seed, and designed for practicing the expected analysis. It must not be described as real YouTube performance data.

## Folder structure
```text
part3_visualization_eda/
├── data/
│   ├── USvideos.csv
│   ├── GBvideos.csv
│   ├── INvideos.csv
│   └── categories.csv
├── outputs/
├── trendpulse_part3_visualization_eda.ipynb
├── README.md
└── LMS_DATASET_README.md
```

## Topics covered
- Dataset loading, profiling, missing-value and duplicate checks
- Date parsing and feature engineering
- Descriptive statistics, skewness and outlier detection
- Five Matplotlib charts
- Two interactive Plotly visualizations (Plotly must be installed)
- Correlation matrix and heatmap
- View-tier funnel using view-count percentiles
- Trending-presence retention at days 2, 3, 5 and 7
- Cohort analysis by first-trending month
- Export of analysis summary tables

## Requirements
```bash
pip install pandas numpy matplotlib plotly jupyter
```

## How to run
1. Keep the `data/` folder beside the notebook.
2. Open the notebook in VS Code or Jupyter.
3. Select a Python kernel with the required packages installed.
4. Run all cells from top to bottom.

The notebook reads files from the relative `data/` folder and writes summary tables to `outputs/`.

## Important metric definitions
- **View-tier funnel:** counts unique valid video-country pairs above progressively higher view-count percentile thresholds. It is not an impressions-to-clicks conversion funnel.
- **Trending-presence retention:** share of valid video-country pairs with a trending-list observation at least 2, 3, 5 or 7 days after their first observed trending date. It is not audience retention.
- **Cohort:** videos grouped by the month of their first observed trending date; the cohort table tracks continued trending-list presence by age day.

## Interpretation caution
The LMS dataset is synthetic. Its README says several patterns were intentionally designed into the generator. Report results as findings from the LMS training dataset only, not as real-world YouTube trends.


## Results snapshot from the LMS synthetic dataset
- Cleaned observation rows: **46,000** (16,000 US; 15,000 GB; 15,000 IN after exact-duplicate removal).
- Highest average views by country in this generated sample: **GB**.
- Highest average views by category in this generated sample: **Music**.
- Most frequent category by record count: **Entertainment**.
- Trending-presence retention: **41.7%** at day 2, **28.3%** at day 3, **13.6%** at day 5, and **7.2%** at day 7.

These figures are descriptive outputs from the provided synthetic training data only. The LMS README explicitly warns that some patterns were intentionally generated.
