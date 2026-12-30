# Zepto Inventory & Pricing Analysis | MySQL

## Project overview

This independent SQL-only portfolio project analyzes a grocery product catalog to identify inventory availability gaps, pricing and discount patterns, and categories with the highest estimated inventory value. The analysis was conducted using  MySQL Workbench.

## Business objectives

- Identify categories with the highest out-of-stock rates.
- Evaluate available inventory and estimated retail inventory value.
- Analyze promotional discounts and identify the highest-discount listings.
- Identify expensive unavailable listings for further replenishment review.
- Rank discounts within categories and segment listings by discount level.

## Dataset source

- Dataset: [Zepto Inventory Dataset](https://www.kaggle.com/datasets/palvinder2006/zepto-inventory-dataset)
- Platform: Kaggle
- Publisher: palvinder2006
- Source file used: `zepto_v2.csv`

This analysis was conducted independently for educational and portfolio purposes and is not affiliated with Zepto. Download the dataset from the original Kaggle page.

## Dataset and data preparation

The source file, `zepto_v2.csv`, contains 3,732 records and nine fields. It includes product names, categories, maximum retail prices (MRP), discounted selling prices, discount percentages, available quantities, weight, stock status, and recorded product quantity.

| Preparation stage | Records |
|---|---:|
| Original CSV | 3,732 |
| Initial MySQL import | 3,728 |
| Missing records recovered using SQL | 4 |
| Validated imported records | 3,732 |
| Duplicate records removed | 2 |
| Final cleaned listings | 3,730 |

Four listings containing commas and quotation marks in product names were skipped during import. They were recovered from the original CSV using a conditional `INSERT INTO ... SELECT` with `NOT EXISTS` to prevent repeat insertions. The names were standardized by removing surrounding quotation marks. The analysis also used `SELECT DISTINCT`, `TRIM()` and `UPPER()` to remove duplicate records and standardize text. The recovered source table was preserved separately from the cleaned analysis table.

## Key performance indicators

| Metric | Result |
|---|---:|
| Cleaned product listings | 3,730 |
| Distinct product names | 1,669 |
| Product categories | 14 |
| Recorded available inventory | 14,948 units |
| Average listed discount | 7.62% |
| Out-of-stock listings | 453 |
| Out-of-stock rate | 12.14% |
| In-stock listings | 3,277 |

## Key findings

### 1. Stock availability

| Category | Out-of-stock listings | Total listings | Out-of-stock rate |
|---|---:|---:|---:|
| Biscuits | 42 | 147 | 28.57% |
| Dairy, Bread & Batter | 28 | 129 | 21.71% |
| Beverages | 28 | 129 | 21.71% |
| Meats, Fish & Eggs | 12 | 63 | 19.05% |
| Health & Hygiene | 13 | 97 | 13.40% |

Biscuits had the highest proportion of unavailable listings, at more than twice the overall rate. Cooking Essentials and Munchies each had 64 unavailable listings, the largest absolute counts in the category results.

### 2. Pricing and promotions

The largest recorded discount was 51%, observed on Dukes Waffy Orange, Chocolate and Strawberry Wafers. Selected Ceres Foods and Chef's Basket listings had 50% discounts.

Fruits & Vegetables had the highest average discount (15.46%), followed by Meats, Fish & Eggs (11.03%). Home & Cleaning had the lowest average discount (5.70%).

### 3. Estimated available inventory value

| Category | Available quantity included | Estimated selling-price inventory value* |
|---|---:|---:|
| Cooking Essentials | 2,186 | 33,736,900 |
| Munchies | 2,186 | 33,736,900 |
| Personal Care | 1,452 | 27,003,900 |
| Paan Corner | 1,452 | 27,003,900 |

*Values are expressed in the original dataset's price units, which have not been independently confirmed. The estimate is discounted selling price multiplied by available quantity for in-stock rows with valid prices. It is not revenue, profit, inventory cost or a verified company-wide balance.

### 4. Expensive unavailable listings

Patanjali Cow's Ghee had the highest MRP among the unavailable listings returned (56,500 in source price units). Other high-priced unavailable listings included MamyPoko Pants, Aashirvaad Atta With Multigrains and Everest Kashmiri Lal Chilli Powder. These are candidates for operational review rather than proven high-demand products.

### 5. Discount segmentation

| Discount segment | Listings | Share |
|---|---:|---:|
| No discount (0%) | 1,178 | 31.58% |
| Low discount (1–10%) | 1,740 | 46.65% |
| Medium discount (11–25%) | 634 | 17.00% |
| High discount (>25%) | 178 | 4.77% |

Low discounts were the most common promotional segment. The query includes all cleaned listings, including the zero-price listing.

### 6. Advanced category ranking

A Common Table Expression (CTE) and `DENSE_RANK()` identified the top three distinct discount levels within each category. This approach intentionally retains ties, so some categories return more than three listings.

## Business recommendations

1. Investigate availability gaps in Biscuits, Dairy, Bread & Batter, and Beverages using stockout duration and demand data.
2. Review categories with the greatest number of unavailable listings, not just the highest percentages.
3. Review the expensive out-of-stock listings alongside demand, lead time and margin before making purchasing decisions.
4. Evaluate promotion effectiveness using sales and margin data rather than discount percentages alone.
5. Validate category assignments and product identifiers before aggregating inventory values across the full catalog.

## SQL techniques

- Data validation and conditional data recovery
- `INSERT INTO ... SELECT`, `NOT EXISTS`, `UNION ALL`
- `SELECT DISTINCT`, `TRIM()`, `UPPER()`
- `COUNT()`, `SUM()`, `AVG()`, `ROUND()`
- `GROUP BY`, `ORDER BY`, `WHERE`, `LIMIT`
- `CASE WHEN` and conditional aggregation
- Common Table Expressions (CTEs)
- Window functions and `DENSE_RANK()`

## Reproduce the analysis

1. Install MySQL Server 8 and MySQL Workbench.
2. Create the `zepto_inventory` database and source table.
3. Import the original CSV and verify the record count.
4. If the four known records are missing, recover them using the conditional SQL insert.
5. Create `zepto_clean` and execute the KPI and business-analysis queries.

Suggested repository layout:

```text
Zepto-SQL-Inventory-Analysis/
├── README.md
└── Zepto_Inventory_Analysis.sql
```

The original CSV can be added if redistribution is permitted by its source license.

## Limitations

- This is a catalog/inventory snapshot, not a sales transaction dataset; sales trends, actual revenue, profit, demand and turnover cannot be established.
- Product names are not guaranteed to be unique product identifiers; multiple categories contain identical or overlapping catalog entries. Category-level inventory results should not be interpreted as independently verified stocks, and overall sums may count repeated listings.
- Zero retail prices and zero weights require review. Invalid prices are excluded from pricing calculations where relevant; zero-weight listings should not be used for unit-price calculations.
- The original currency scale is not verified, so monetary results are kept in source units.
- The specific cause of the four skipped rows was not independently confirmed from import logs.

## Tools

 | MySQL Workbench | SQL
