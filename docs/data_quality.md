# Data Quality

This project uses dbt tests to validate structural and business assumptions in the analytical models.

## Test categories

| Test type | Purpose |
| --- | --- |
| `not_null` | Ensures required fields are populated |
| `unique` | Ensures primary keys are unique |
| `accepted_values` | Ensures categorical values are within expected domains |
| `relationships` | Ensures foreign keys map to valid dimension records |

## Current test coverage

The project currently has 59 passing dbt tests.

Tests cover:

- primary keys in dimensions;
- required identifiers in staging and fact models;
- accepted order statuses;
- accepted payment types;
- accepted review scores;
- relationships from fact tables to dimensions.

## Examples

### Order status domain

`stg_orders.order_status` must be one of:

```text
created
approved
invoiced
processing
shipped
delivered
unavailable
canceled
```

### Review score domain

`stg_order_reviews.review_score` must be one of:

```text
1, 2, 3, 4, 5
```

### Fact-to-dimension integrity

`fct_order_items.product_id` must exist in `dim_products.product_id`.

This prevents item-level facts from referencing unknown products.

## Data profiling observations

### Missing product categories

The source product table contains 610 products without a category.

This is handled intentionally:

- staging preserves the nulls;
- marts convert missing categories to `unknown` for BI usability.

### Missing payment and review aggregates

`fct_orders` contains all 99,441 orders.

Not all orders have related payment or review records:

| Metric | Count |
| --- | --- |
| Orders with payment aggregate | 99,440 |
| Orders with review aggregate | 98,673 |

The corresponding mart columns are nullable by design.

## Running tests

```bash
uv run dbt test --project-dir dbt/olist_analytics
```

Expected result:

```text
Done. PASS=59 WARN=0 ERROR=0 SKIP=0 NO-OP=0 TOTAL=59
```
