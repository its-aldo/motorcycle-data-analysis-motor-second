# Used Motorcycle Data Analysis — SQL & Power BI

## Project Overview

This project analyzes **199 used motorcycle records** to understand pricing, inventory composition, mileage, transmission, engine capacity, and fuel efficiency.

The project is designed as an end-to-end **Data Analyst portfolio project**:

**Raw CSV → SQL Server → Data Cleaning & Validation → SQL Analysis → Power BI Dashboard → Business Insights**

## Business Problem

A used motorcycle dealer wants to understand its inventory and pricing patterns in order to support better:

- inventory decisions
- pricing decisions
- motorcycle segmentation
- customer targeting

## Dataset

| Item             |     Value |
| ---------------- | --------: |
| Rows             |       199 |
| Columns          |         9 |
| Year range       | 2011–2019 |
| Motorcycle types |         4 |
| Transmissions    |         3 |

### Columns

| Column        | Description       |
| ------------- | ----------------- |
| `model`       | Motorcycle model  |
| `tahun`       | Production year   |
| `harga`       | Motorcycle price  |
| `transmisi`   | Transmission type |
| `odometer`    | Mileage           |
| `jenis`       | Motorcycle type   |
| `pajak`       | Tax value         |
| `konsumsiBBM` | Fuel efficiency   |
| `mesin`       | Engine capacity   |

## Data Cleaning

The raw dataset was profiled before analysis.

### Findings

- 199 records were available.
- No duplicate rows were identified.
- `mesin` contained 2 missing value.
- `pajak` contained 6 missing value.
- Several model values contained leading/trailing whitespace.
- `BeAT`, ` BeAT`, and `BeAT` were normalized to `BeAT`.

### Cleaning rules

1. Trim whitespace from categorical columns.
2. Treat non-positive engine capacity as missing.
3. Impute Missing Engine Capacity (mesin):
   -Impute missing value for Vario 125 as 125 cc based on model specifications.
   -Impute missing value for Revo as 110 cc based on model specifications.
4. Impute Missing Tax (pajak): Impute missing tax values using the rounded average tax per motorcycle category (ROUND(AVG(pajak), 0) grouped by jenis).
5. Create `umur_motor` for analysis.

> Note: The raw dataset is preserved unchanged in `data/raw/`. Cleaning is performed separately so the original data remains auditable.

## SQL Skills Demonstrated

- `SELECT`
- `WHERE`
- `DISTINCT`
- `GROUP BY`
- `HAVING`
- Aggregate functions
- `CASE WHEN`
- CTE
- Subquery
- Window functions
- `RANK()`
- `ROW_NUMBER()`
- Data cleaning
- Data validation
- Analytical views

## Main Business Questions

1. Which motorcycle models are most common in the inventory?
2. Which motorcycle types have the highest average prices?
3. How does average price change by production year?
4. Does mileage relate to motorcycle price?
5. Which transmission has the highest average price?
6. Which models have the best fuel efficiency?
7. Which models have the highest and lowest average prices?
8. Which motorcycle categories should receive inventory/pricing attention?

## Initial Findings

Based on the cleaned dataset:

- **Skuter** is the largest category with 107 records.
- **Vario 125** is the most common model with 63 records.
- **Trail** has the highest average price among motorcycle types, at approximately 22,915.
- **Kopling** has the highest average price among transmission types, at approximately 16,517.
- Average price varies substantially by production year, with 2019 motorcycles having the highest average price in this dataset.
- Vario 125 has both a large inventory count and a relatively high average price, making it an important model for further pricing analysis.

> These findings are descriptive and should be interpreted within the scope and quality of this dataset.

## Power BI Dashboard

The dashboard is designed around four sections:

### KPI

- Total Motorcycles
- Average Price
- Average Odometer
- Average Fuel Efficiency

### Inventory Analysis

- Inventory by Model
- Inventory by Motorcycle Type

### Pricing Analysis

- Average Price by Type
- Average Price by Year

### Relationship Analysis

- Price vs Odometer
- Fuel Efficiency by Model

Recommended slicers:

- Model
- Jenis
- Transmisi
- Tahun

Place the Power BI `.pbix` file in the `powerbi/` folder after creating the dashboard.

## Project Structure

```text
motorcycle-data-analysis/
│
├── README.md
│
├── data/
│   ├── raw/
│   │   └── motor_second.csv
│   └── cleaned/
│       └── motor_second_clean.csv
│
├── sql/
│   ├── Penjualan_motor.sql
│
├── powerbi/
│   └── README.md
│
├── images/
│   └── dashboard.png
│
└── docs/
    └── data_dictionary.md
```

## Tools

- SQL Server
- Power BI Desktop
- GitHub
- CSV

## Portfolio Outcome

This project demonstrates an end-to-end workflow for a Data Analyst:

**Data Cleaning → Data Validation → SQL Analysis → Visualization → Business Insight → Recommendation**
