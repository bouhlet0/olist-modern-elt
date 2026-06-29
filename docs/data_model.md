# Data Model

## Modeling approach

The project uses a layered dbt model:

```text
raw -> staging -> intermediate -> marts
```

Each layer has a specific responsibility.

## Raw layer

Raw tables are loaded from CSV files into PostgreSQL by the Python ingestion script.

Raw tables include technical metadata columns:

| Column | Purpose |
| --- | --- |
| `_ingested_at` | UTC timestamp when the file was loaded |
| `_source_file` | Source CSV filename |
| `_row_number` | Original row number within the CSV load |

Raw tables are not used directly for analytics.

## Staging layer

Staging models clean and standardize source data.

Responsibilities:

- select useful columns;
- rename misspelled or unclear source fields;
- cast fields to appropriate SQL types;
- preserve source grain;
- avoid business aggregations.

Examples:

| Model | Grain |
| --- | --- |
| `stg_orders` | one row per order |
| `stg_order_items` | one row per order item |
| `stg_products` | one row per product |
| `stg_customers` | one row per customer |
| `stg_order_payments` | one row per payment record |
| `stg_order_reviews` | one row per review record |

## Intermediate layer

Intermediate models contain reusable transformations that are not final business-facing tables.

Current models:

| Model | Grain | Purpose |
| --- | --- | --- |
| `int_order_payments` | one row per order | Aggregates payment records to order level |
| `int_order_reviews` | one row per order | Aggregates review records to order level |

## Marts layer

Marts are business-facing tables designed for analytics and BI.

### Dimensions

| Model | Grain | Purpose |
| --- | --- | --- |
| `dim_customers` | one row per customer | Customer geography and identifiers |
| `dim_products` | one row per product | Product attributes and category labels |
| `dim_sellers` | one row per seller | Seller geography and identifiers |

### Facts

| Model | Grain | Purpose |
| --- | --- | --- |
| `fct_order_items` | one row per order item | Item-level revenue, freight, seller, product, and delivery fields |
| `fct_orders` | one row per order | Order-level payments, reviews, status, and delivery metrics |

## Important modeling decisions

### Nullable product categories

The source product table contains 610 products with missing `product_category_name`.

The staging layer preserves these null values because they reflect the source data. The mart layer replaces missing category values with `unknown` in `dim_products` to make BI usage easier.

### Left joins in fact models

Fact models use left joins from their base grain.

For example, `fct_order_items` starts from `stg_order_items` and left joins order information. This preserves all order item records, even if enrichment data is missing.

The project uses dbt relationship tests to detect broken references instead of hiding them through inner joins.

### Nullable payment and review fields

`fct_orders` preserves all 99,441 orders.

Observed coverage:

| Metric | Count |
| --- | --- |
| Total orders | 99,441 |
| Orders with payment aggregate | 99,440 |
| Orders with review aggregate | 98,673 |

Therefore, `total_payment_value` and `avg_review_score` are intentionally nullable.
