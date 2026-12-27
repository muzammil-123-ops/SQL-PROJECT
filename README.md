# SQL-PROJECT
# APPLE SALES AND WARANTY ANALYSIS (MySQL)

A MySQL project that loads retail sales, store, product, category and warranty data from CSV files, links the tables, checks data quality and answers business questions about sales, revenue and warranty claims.

**Author:** Muzammil

## Database

Database name: `sql_projectmuzammil`

| Table | Source file | Columns |
|---|---|---|
| `sales` | `sales.csv` | `sale_id` (PK), `sale_date`, `store_id`, `product_id`, `quantity` |
| `stores` | `stores.csv` | `Store_ID` (PK), `Store_Name`, `City`, `Country` |
| `products` | `products.csv` | `Product_ID` (PK), `Product_Name`, `Category_ID`, `Launch_Date`, `Price` |
| `categories` | `category.csv` | `category_id` (PK), `category_name` |
| `warranty` | `warranty.csv` | `claim_id` (PK), `claim_date`, `sale_id`, `repair_status` |

The warranty data is first loaded into a table named `claims`, which is then renamed to `warranty`.

### Relationships

- `sales.store_id` → `stores.Store_ID`
- `sales.product_id` → `products.Product_ID`
- `products.Category_ID` → `categories.category_id`
- `warranty.sale_id` → `sales.sale_id`

## Requirements

- MySQL 8.0 or later (needed for `RANK()` and CTEs)
- A MySQL client such as MySQL Workbench
- The five CSV files listed above

## Setup

1. Enable local file loading on the server with `SET GLOBAL local_infile = 1;`. The client must allow it too. In MySQL Workbench, add `OPT_LOCAL_INFILE=1` under the connection's advanced options.
2. Change the file paths in each `LOAD DATA LOCAL INFILE` statement to where your CSV files are.
3. Run `SQL_FINAL_PROJECT.sql` **section by section**, with these adjustments:
   - Skip `drop table sales;` on a new database.
   - Run `rename table claims to warranty;` before any query that uses `warranty`.
   - Add the `fk_sales` constraint only once. The script repeats it.

The script was written with Windows paths and line endings (`\r\n`). On Linux, table names can be case-sensitive, so make their capitalization consistent.

## Data preparation

- `sale_date` is converted from `dd-mm-yyyy` text to a `DATE` while loading.
- `sale_id` and `product_id` are checked for duplicates.
- The `sales` columns are checked for null values.

## Business questions

1. What are the total units sold and total revenue?
2. What is the average product price?
3. Which category generates the highest revenue?
4. Which store has the highest sales quantity?
5. How do products rank by units sold?
6. How many warranty claims were made?
7. Which products sold more than the average product?
8. How can products be grouped by price? (expensive: 900 and above, affordable: 500 to below 900, cheaper: below 500)
9. Which sales are high or low quantity? (high: 5 or more, low: below 5)
10. Which products have never been sold?

## Key findings

| Area | Finding |
|---|---|
| Sales | 1,040,200 sales records, 5,721,344 units, about $6.17 billion revenue |
| Trend | About 1.17 million units a year from 2020 to 2023. 2024 is incomplete, with a similar daily pace to 2023 |
| Price | Average $1,078, median $1,149, range $231 to $1,965 |
| Category | Tablet leads revenue at $953M (15.5%), then Accessories ($927M) and Smartphone ($865M). Accessories sells the most units (899,734) |
| Stores | Apple Southland leads by units (77,795), Apple Dubai Mall by revenue ($84.5M). Stores are very close |
| Products | 44 of 89 products sell above the average of 64,285 units. Demand is spread fairly evenly |
| Unsold products | None |
| Warranty | 30,000 claims (about 2.9 per 100 sales records). 50.6% are Pending or In Progress |

## Recommendations

1. **Work through open warranty claims.** 15,177 are Pending or In Progress. Break them down by age and store to find delays, and review why roughly a quarter of claims are Rejected.
2. **Set separate goals for revenue and units.** Tablets earn the most while Accessories sell the most units. Test tablet and accessory bundles in a few stores first, since this data doesn't show which items are bought together.

## Skills demonstrated

Table creation, CSV loading, date conversion, primary and foreign keys, joins, aggregation, subqueries, CTEs, window functions and conditional logic.
