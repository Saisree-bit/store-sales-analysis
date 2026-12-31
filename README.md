# Store Sales Analysis (Python, pandas)

An end-to-end analysis of six months of grocery store sales: cleaning messy billing data, finding which products really make money, and discovering when sales peak.

> **Note:** the dataset is synthetic. I generated it with `make_data.py` so the project can be shared publicly. The figures illustrate the method and are not facts about a real shop.

## Business questions

1. Which products bring in the most revenue and the most profit?
2. Which products have thin margins?
3. Which weekdays and months are busiest?
4. How big is the festival-week spike, and how should the shop prepare for it?

## Dataset

- 183 days of billing records, 1 June to 30 November 2026
- 15 products across 9 categories
- 34,563 raw rows, 34,463 after cleaning (one row is one item sold on a bill)
- Columns: bill number, date, customer ID, product, category, quantity, cost price, selling price, payment mode

## Data cleaning

The raw data contains typical real-world problems, which I fixed in the notebook:

- **Inconsistent product names:** lowercase names with trailing spaces were standardised, bringing the product list back to 15 distinct items.
- **100 duplicate rows:** removed, because they would count the same sale twice and inflate revenue.
- **151 missing payment modes:** labelled "Unknown" instead of deleting the rows or guessing, so no real sales were lost.
- **Dates stored as text:** converted to real dates so sales can be grouped by month and weekday.
- **New columns:** revenue, profit, month and weekday.

## Key findings

| # | Finding | Evidence | Suggested action |
|---|---------|----------|------------------|
| 1 | The top revenue product is not the top profit product | Sunflower Oil has the highest revenue (about ₹6.9 lakh) but only a 9.2% margin. Toor Dal earns the most profit (₹91,960) | Review oil pricing and protect Toor Dal stock |
| 2 | Four staples sell a lot but earn little | Oil, milk, rice and sugar are about 39% of revenue but only 28% of profit | Keep them competitively priced to bring customers in |
| 3 | Spices punch above their weight | Turmeric and red chilli are about 6% of revenue but 12% of profit, with margins of 30% and 25% | Promote spices at the checkout counter |
| 4 | Weekends are the busiest days | A weekend day earns about ₹25,700 against ₹19,400 on a weekday (32.7% more). Weekends are 28.4% of days but 34.5% of revenue | Fill shelves before Saturday and add weekend staff |
| 5 | The festival week is a big, short spike | 3-8 November averaged about ₹35,200 per day, about 67% above ordinary days of the same type, worth roughly ₹85,000 extra | Stock up and add staff for festival weeks |

**Method notes**

- Revenue per day was used instead of totals, because Monday occurs 27 times in the period and every other weekday 26 times.
- The festival window includes two weekend days, so it was compared with normal weekdays and weekends separately. This lowered the boost only slightly, from 69.9% to 67.3%.
- A monthly view hides the festival spike: November as a whole was only about 10% above the other months.
## Charts

**Weekend days earn about a third more than weekdays**

![Average revenue per day by weekday](images/weekday_revenue_per_day.png)

**The festival week (shaded) is a short, sharp spike that a monthly view hides**

![Daily revenue with the festival week shaded](images/daily_revenue.png)

**Toor Dal earns the most profit, while oil and milk earn little for their sales**

![Total profit by product](images/profit_by_product.png)


## SQL analysis

The same cleaned data is loaded into a SQLite database and queried with SQL. The database is built by `Notebook/sql_analysis.ipynb`, and every query is saved in [`queries.sql`](queries.sql).

**Tables**

- `sales`: the cleaned billing lines (34,463 rows)
- `suppliers`: one supplier per product (supplier names are made up)

**What the queries cover**

- Filtering and sorting: `WHERE`, `ORDER BY`, `LIMIT`
- Summaries by group: `GROUP BY` with `SUM`, `COUNT` and `AVG` (revenue and profit per product, month and weekday)
- Calculated columns: profit margin and revenue per day
- `CASE` to put weekdays in calendar order
- A `JOIN` between sales and suppliers, with a row-count check so the join neither drops nor duplicates rows

**Example result: revenue, profit and margin by supplier**

| Supplier | Revenue (Rs) | Profit (Rs) | Margin |
|----------|--------------|-------------|--------|
| Lakshmi Wholesale | 1,569,299 | 215,247 | 13.7% |
| Annapurna Agencies | 1,384,950 | 190,611 | 13.8% |
| Sai Daily Needs | 597,515 | 94,650 | 15.8% |
| Balaji Distributors | 327,828 | 61,340 | 18.7% |

Lakshmi Wholesale supplies the staples, which sell in volume but earn the least per rupee, while Balaji Distributors is the smallest supplier with the best margin.

**To rebuild the database:** run the cells in `Notebook/sql_analysis.ipynb`. They create `Data/store_sales.db` from `Data/sales_clean.csv`, so the database file is not stored in this repository.

## Sales forecast

A simple forecast, tested on data it had not seen. The last 28 days (3-30 November) were held out, and each day was predicted with the average revenue of the same weekday in the 155 training days (1 June to 2 November). The code is in `Notebook/forecast.ipynb`.

![Forecast vs actual revenue, 3-30 November](images/forecast_vs_actual.png)

| Period | Weekday forecast: average error | One-number baseline: average error | Improvement |
|--------|--------------------------------|------------------------------------|-------------|
| All 28 days | Rs 5,100 | Rs 5,970 | 15% lower |
| Without the festival week | Rs 2,652 (14.8%) | Rs 3,680 | 28% lower |
| Festival week only (6 days) | Rs 14,073 (40.0%) | not compared | |

**What the test shows**

- On ordinary days the forecast is off by about Rs 2,650 a day (14.8%), and the weekday pattern beats a single overall average by 28%.
- It misses the festival week by about 40%. The training days contain no festival days, so the model predicted ordinary days. The missed revenue (6 days x about Rs 14,000) is close to the roughly Rs 85,000 of extra festival revenue found in the festival analysis.
- A better version would add a festival flag or a known festival uplift. This one is deliberately simple, so its limit is easy to see.

*The data is synthetic, so the figures illustrate the method and are not facts about a real shop.*

## Power BI dashboard

An interactive dashboard built from `Data/sales_clean.csv`, with DAX measures for total revenue, total profit, margin % and revenue per day.

![Store sales dashboard](Dashboard/store_sales_dashboard.png)

**What it shows**

- Summary cards: total revenue, total profit and margin %
- Revenue per day by month and by weekday (per-day figures, so months and weekdays compare fairly)
- Daily revenue trend, including the November festival peak
- Profit by product and revenue by payment mode
- A category slicer that filters every visual

**Files:** `Dashboard/store_sales_dashboard.pbix` (open it with Power BI Desktop, which is free for Windows) and `Dashboard/store_sales_dashboard.pdf` (a printable copy of the page).


*The report contains the imported data, so it opens without the CSV. Refreshing it requires changing the data source path to your own copy of `Data/sales_clean.csv`. The data is synthetic.*

## Excel analysis

A category summary built in Excel from the cleaned data (synthetic).

- Pivot table of revenue, profit and margin % by category, with a calculated field
- VLOOKUP to look up a category's margin %
- SUMIFS to total a category's revenue from the raw rows
- Column chart of profit margin % by category

Spices has the highest margin (26.7%) and Dairy the lowest (7.4%).

![Profit margin % by category, chart built in Excel](images/excel_margin_chart.png)

File: `Excel/store_sales_excel.xlsx`

## Repository structure

```
store-sales-analysis/
├── Data/
│   ├── sales_raw.csv       (generated data, with deliberate mess)
│   └── sales_clean.csv     (cleaned data used for the analysis)
├── Notebook/
│   ├── analysis.ipynb      (cleaning, analysis, charts and findings)
│   ├── sql_analysis.ipynb  (builds the SQLite database and runs the queries)
│   └── forecast.ipynb      (weekday forecast tested on held-out days)
├── images/                 (charts used in this README)
├── Excel/                  (Excel pivot table, formulas and chart)
├── Dashboard/
│   ├── store_sales_dashboard.pbix  (Power BI report)
│   ├── store_sales_dashboard.pdf   (printable copy)
│   └── store_sales_dashboard.png   (dashboard screenshot)
├── queries.sql             (all SQL queries)
├── make_data.py            (creates the synthetic dataset)
└── README.md
```

## How to run

1. Install Python 3.10 or newer, then install the libraries:

   ```
   pip install pandas numpy matplotlib jupyter
   ```

2. Generate the raw data:

   ```
   python make_data.py
   ```

3. Open `Notebook/analysis.ipynb` in VS Code or Jupyter and choose **Run All**.

*Built and tested on Windows. On macOS or Linux, folder names are case-sensitive, so rename `Data` and `Notebook` to lowercase if a file path is not found.*


## Skills demonstrated

- **Python and pandas:** loading, inspecting, cleaning and reshaping data (`groupby`, `agg`, `fillna`, `drop_duplicates`, date handling)
- **SQL (SQLite):** `SELECT`, `WHERE`, `GROUP BY`, aggregate functions, `CASE` and `JOIN`, with a row-count check after joining
- **Excel:** pivot table with a calculated field, VLOOKUP, SUMIFS and a column chart
- **Power BI:** DAX measures, slicers and an interactive dashboard (revenue, profit, margin %, revenue per day)
- **Forecasting:** weekday-average forecast tested on 28 held-out days, compared with a one-number baseline, with separate error figures for ordinary days and the festival week
- **Data cleaning:** duplicates, inconsistent text, missing values and wrong data types
- **Exploratory analysis:** revenue, profit and margin by product; patterns by month, weekday and festival days
- **Fair comparisons:** per-day averages and like-for-like benchmarks instead of raw totals
- **Visualisation:** matplotlib charts and Power BI visuals (bar, line and donut charts, cards, slicers)
- **Business communication:** every finding comes with evidence and a suggested action
- **Git and GitHub:** version control, merging, and publishing a project

## Next steps (planned)

- Add a second dashboard page with margin % by product and a top-customers table
- Add a festival flag so the forecast can anticipate festival weeks

## Author

Saisree, [GitHub: Saisree-bit](https://github.com/Saisree-bit)

