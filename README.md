# Superstore Sales Analysis with SQL and Python

An end-to-end data analysis of a US retail business (9,994 order lines, 2015-2018): clean the data with **pandas**, load it into **SQLite**, answer business questions with **SQL** (CTEs and window functions), and visualize the results with **matplotlib**.

**Author:** Vedant Konale
**Companion project:** an interactive Excel dashboard built on the same dataset (the SQL results match the Excel figures).

## Business questions
1. How large is the business, and is it growing?
2. Which products and regions make or lose money?
3. Do discounts help or hurt profit?
4. Is there seasonality, and how concentrated are the customers?

## Key findings
- **$2.30M sales, $286K profit (12.5% margin).** Sales grew 51% from 2015 to 2018.
- **Discounts are the biggest profit leak.** Undiscounted orders earn a 29.5% margin; orders discounted over 40% have a -77.4% margin. Line items discounted over 20% lost about $135K.
- **Tables, Bookcases and Supplies lose money overall.** Furniture in the Central region has a negative margin.
- **Loss-making states (Texas, Ohio, Pennsylvania, Illinois) average a 32-39% discount** versus about 16% overall.
- **Sales peak every September to December.**
- **The top 10% of customers generate 30.9% of sales.**

![Profit by discount band](images/03_profit_by_discount_band.png)
![Profit by sub-category](images/02_profit_by_subcategory.png)

## SQL techniques used
CTEs, `LAG()` for year-over-year growth, `RANK()`, `NTILE()`, moving average with a window frame (`ROWS BETWEEN 2 PRECEDING AND CURRENT ROW`), `SUM() OVER ()` for percent-of-total, `CASE WHEN` bucketing, date arithmetic with `julianday()`, `GROUP BY` / `HAVING`.
All 10 queries are in [`sql/queries.sql`](sql/queries.sql) and in the notebook.

## Project structure
```
data/        superstore_raw.csv (original, with blank rows), superstore_clean.csv
sql/         queries.sql
notebooks/   Superstore_SQL_Python_Analysis.ipynb (cleaning, SQL, charts, conclusions)
images/      charts exported from the notebook
```

## Data cleaning steps
- Removed 806 blank rows from the raw file.
- Converted order and ship dates to real dates.
- Filled 11 missing postal codes (all Burlington, Vermont, filled with 05401).
- Checked for duplicates (none) and renamed columns to snake_case for SQL.

## How to run
```bash
pip install -r requirements.txt
cd notebooks
jupyter notebook Superstore_SQL_Python_Analysis.ipynb
```
Run all cells. The notebook builds the SQLite database `data/superstore.db` and re-creates the charts.

## Data source and limitations
Sample Superstore is a widely used practice dataset of fictional US retail orders. It has no cost or marketing data, so the analysis shows association, not proof that discounts cause losses.
