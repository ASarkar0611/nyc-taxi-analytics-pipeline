# NYC Yellow Taxi Analytics Pipeline
### End-to-end analytics engineering project built with dbt, DuckDB, Python, and Tableau

![Dashboard Preview](outputs/chart1_borough_revenue.png)

---

## Project Overview

This project builds a production-style analytics pipeline on 9.3 million NYC Yellow 
Taxi trips from Q1 2023. It demonstrates the full analytics engineering workflow — 
from raw data ingestion through dimensional modeling, statistical analysis, 
and executive dashboard delivery.

**Live Dashboard:** [NYC Yellow Taxi Analytics — Q1 2023](https://public.tableau.com/app/profile/arunita.sarkar/viz/NYCYellowTaxiAnalyticsQ12023/NYCTaxiAnalytics#1)

---

## Business Questions Answered

1. Which boroughs generate the most revenue and how does it vary over time?
2. When do fares spike above average and what drives surge pricing patterns?
3. Which pickup zones produce the best outcomes for drivers when combining 
   revenue per mile, tip percentage, and trip volume?

---

## Tech Stack

| Tool | Purpose |
|---|---|
| **dbt Core** | Data transformation, testing, documentation |
| **DuckDB** | Local analytical database / data warehouse |
| **Python** | Statistical analysis, scoring model, visualization |
| **Tableau Public** | Executive dashboard |
| **Git** | Version control |

---

## Architecture
```
Raw Layer (DuckDB)
├── raw_trips          9,384,487 rows — NYC TLC parquet files
└── raw_zones                265 rows — Zone lookup CSV

Staging Layer (dbt views)
├── stg_trips          Cleaned, renamed, filtered
└── stg_zones          Cleaned, renamed, enriched
                       16 automated data quality tests

Marts Layer (dbt tables)
├── fct_trips          Fully enriched fact table
│                      revenue_per_mile, tip_percentage,
│                      time_of_day_bucket, borough + zone names
├── dim_zones          Zone performance scorecard
│                      Revenue rankings, peak hours
├── fct_daily_stats    Pre-aggregated daily metrics
│                      Optimized for dashboard performance
└── dim_time           Hourly surge pattern analysis
                       Fare index by hour × day of week

Python Analysis
├── Borough Revenue Analysis
├── Surge Pattern Detection
└── Zone Efficiency Scoring Model

Tableau Dashboard
└── NYC Yellow Taxi Analytics — Q1 2023
```

---

## Data Pipeline Flow
```
NYC TLC Website
      ↓
Parquet files (3 months)
      ↓
DuckDB raw tables
      ↓
dbt staging models (clean + test)
      ↓
dbt mart models (transform + enrich)
      ↓
Python analysis (analyze + score)
      ↓
Tableau dashboard (visualize + publish)
```

---

## Key Findings

### 1. Borough Revenue
- Manhattan dominates total revenue at ~$180M across Q1 2023
- Queens generates ~$50 more revenue per trip than Manhattan
  due to JFK and LaGuardia airport runs
- A clear weekly cycle is visible — revenue dips consistently
  on weekends across all boroughs

### 2. Surge Patterns
- Surge peaks at 4am-6am on weekdays, not weekend evenings
- Wednesday 4am has the highest fare index at 145.94 —
  46% above average fares
- Weekend evenings have high volume but average fares —
  driver supply meets demand during nightlife hours

### 3. Zone Efficiency
- Upper East Side South scores highest (61.34/100) combining
  strong revenue per mile, high tips, and massive trip volume
- Airport zones do NOT top efficiency rankings despite high fares —
  long waits between trips drag composite scores down
- Tip percentage is the most differentiating factor across
  Manhattan, Brooklyn, and Queens zones

---

## Data Quality

- 16 automated dbt tests covering null checks, uniqueness,
  and accepted value validation
- Identified and filtered invalid dates in source data
  (records dating back to 2002 — meter calibration errors)
- Filtered out EWR (Newark Airport) — outside NYC scope
- Removed zones with borough = 'N/A' and 'Unknown'

---

## Project Structure
```
nyc-taxi-analytics-pipeline/
│
├── taxi_pipeline/              dbt project
│   ├── models/
│   │   ├── staging/
│   │   │   ├── stg_trips.sql
│   │   │   ├── stg_zones.sql
│   │   │   ├── _sources.yml
│   │   │   └── _staging_models.yml
│   │   └── marts/
│   │       ├── fct_trips.sql
│   │       ├── dim_zones.sql
│   │       ├── fct_daily_stats.sql
│   │       └── dim_time.sql
│   └── dbt_project.yml
│
├── 01_load_raw_data.ipynb      Raw data loading
├── 02_python_analysis.ipynb    Analysis + scoring model
│
├── outputs/
│   ├── chart1_borough_revenue.png
│   ├── chart2_daily_trend.png
│   ├── chart3_borough_trend.png
│   ├── chart4_surge_heatmap.png
│   └── chart5_zone_efficiency.png
│
└── README.md
```

---

## How to Reproduce

### Prerequisites
- Python 3.11
- Git

### Setup
```bash
# Clone the repository
git clone https://github.com/ASarkar0611/nyc-taxi-analytics-pipeline
cd nyc-taxi-analytics-pipeline

# Create virtual environment
python -m venv venv
venv\Scripts\activate        # Windows
source venv/bin/activate     # Mac/Linux

# Install dependencies
pip install duckdb pandas numpy matplotlib seaborn 
pip install plotly jupyterlab scikit-learn dbt-duckdb
```

### Download Data
1. Go to https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page
2. Download Yellow Taxi parquet files for Jan, Feb, Mar 2023
3. Download Taxi Zone Lookup CSV
4. Place all files in `data/` folder

### Run the Pipeline
```bash
# Load raw data
jupyter lab
# Run 01_load_raw_data.ipynb top to bottom

# Run dbt pipeline
cd taxi_pipeline
dbt run
dbt test

# Run analysis
jupyter lab
# Run 02_python_analysis.ipynb top to bottom
```

---

## Data Source

NYC Taxi & Limousine Commission Trip Record Data  
https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page

---

*Built by Arunita Sarkar — [LinkedIn](https://linkedin.com/in/arunitasarkar18) 
| [Tableau Dashboard](https://public.tableau.com/app/profile/arunita.sarkar/viz/NYCYellowTaxiAnalyticsQ12023/NYCTaxiAnalytics#1)*