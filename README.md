# E-Commerce Data Warehouse Project

## Project Overview

This project demonstrates how raw transactional e-commerce data can be transformed into an analytics-ready data warehouse using PostgreSQL and dbt.

The project follows an ELT approach. Raw operational data is first loaded into the Bronze layer, then cleaned and standardized in the Silver layer, enriched through Intermediate models, and finally modeled into the Gold layer using a star schema with fact and dimension tables.

The project also implements SCD Type 2 for the customer dimension using dbt snapshots. This allows customer attribute changes, such as city changes, to be tracked historically without losing previous versions.

The final data warehouse supports business questions related to revenue, customer behavior, product performance, payment success, city-level sales, and monthly sales trends.

---

## Business Problem

An e-commerce company stores its daily transactional data in operational tables such as customers, orders, order items, products, categories, and payments.

This structure is suitable for running the application, but it is not optimized for analytical reporting. Business teams need reliable, consistent, and easy-to-query datasets to analyze sales performance, customer behavior, product trends, and payment success.

In addition, some customer attributes can change over time. For example, a customer may move from one city to another. If only the latest customer information is stored, historical reports may become inaccurate.

This project solves that problem by designing a structured data warehouse with:

- Bronze, Silver, Intermediate, and Gold layers
- Star schema modeling
- Fact and dimension tables
- dbt data quality tests
- SCD Type 2 customer history tracking
- Analytical SQL queries for business reporting

---

## Tech Stack

- PostgreSQL
- dbt
- Docker
- SQL
- DBeaver
- PowerShell
- Git / GitHub

---

## Architecture

The project uses a layered data architecture:

```text
E-Commerce OLTP Data
        ↓
Bronze Layer
        ↓
Silver / Staging Layer
        ↓
Intermediate Layer
        ↓
Gold Layer / Star Schema
        ↓
Analytics Queries / BI
Layer Responsibilities
Layer	Purpose
Bronze	Stores raw source-like operational data
Silver / Staging	Cleans and standardizes raw data
Intermediate	Prepares reusable joins, calculations, and aggregations
Gold	Contains final analytics-ready fact and dimension tables
Snapshots	Tracks historical changes for SCD Type 2 dimensions
Source Tables

The Bronze layer contains raw e-commerce operational tables:

Table	Description
bronze.customers	Raw customer data
bronze.categories	Product category data
bronze.products	Product master data
bronze.orders	Order header data
bronze.order_items	Order line item data
bronze.payments	Payment transaction data
dbt Project Structure
ecommerce_dwh/
│
├── analyses/
│   ├── monthly_revenue.sql
│   ├── revenue_by_category.sql
│   ├── top_customers.sql
│   ├── average_order_value.sql
│   ├── payment_method_performance.sql
│   └── city_revenue.sql
│
├── macros/
│   └── generate_schema_name.sql
│
├── models/
│   ├── staging/
│   │   ├── sources.yml
│   │   ├── schema.yml
│   │   ├── stg_customers.sql
│   │   ├── stg_categories.sql
│   │   ├── stg_products.sql
│   │   ├── stg_orders.sql
│   │   ├── stg_order_items.sql
│   │   └── stg_payments.sql
│   │
│   ├── intermediate/
│   │   ├── int_order_items_enriched.sql
│   │   └── int_orders_payments.sql
│   │
│   └─├── marts/
│   ├── schema.yml
│   ├── dimensions/
│   │   ├── dim_customer.sql
│   │   ├── dim_customer_scd.sql
│   │   ├── dim_product.sql
│   │   └── dim_date.sql
│   │
│   ├── facts/
│   │   ├── fact_order_items.sql
│   │   └── fact_orders.sql
│   │
│   └── metrics/
│       └── metrics.sql
│
├── snapshots/
│   └── customers_snapshot.sql
│
├── seeds/
├── tests/
├── dbt_project.yml
└── README.md
Data Flow

The project follows an ELT approach:

Extract:
Data is extracted from source-like e-commerce operational tables.

Load:
Raw data is loaded into the Bronze layer.

Transform:
dbt transforms Bronze data into Silver, Intermediate, and Gold models.

Final flow:

Bronze → Silver/Staging → Intermediate → Gold/Star Schema

Customer history tracking flow:

stg_customers
      ↓
customers_snapshot
      ↓
dim_customer_scd
      ↓
fact_orders / fact_order_items
Data Modeling

The Gold layer is modeled using a star schema.

Dimension Tables
Table	Description
gold.dim_customer	Current customer dimension
gold.dim_customer_scd	SCD Type 2 customer dimension with historical versions
gold.dim_product	Product dimension enriched with category information
gold.dim_date	Date dimension generated from order dates
Fact Tables
Table	Grain
gold.fact_order_items	One row per order item
gold.fact_orders	One row per order
Star Schema
                  dim_customer_scd
                         |
dim_product — fact_order_items — dim_date

In addition to the order-item-level fact table, the project also includes an order-level fact table:

fact_orders

This allows both product-level and order-level analysis.

Grain Decisions

Grain definition is one of the most important decisions in data warehouse design.

fact_order_items

Grain:

One row represents one product line item within an order.

This table is used for:

Product-level revenue analysis
Category-level sales analysis
Quantity sold analysis
Brand-level performance
Customer-level product purchase analysis
fact_orders

### Metric Mart

In addition to fact and dimension tables, the Gold layer includes a daily e-commerce metric mart.

| Table | Description |
|---|---|
| `gold.metrics` | Daily metric mart that standardizes key e-commerce business metrics |

This model provides a single source of truth for commonly used business metrics such as total orders, paid orders, net revenue, average order value, payment success rate, and total quantity sold.

Grain:

One row represents one order.

This table is used for:

Total order count
Average order value
Payment method analysis
Order-level revenue analysis
Order status analysis
Surrogate Key Strategy

In the first version of the project, source system IDs were used as surrogate-like keys:

customer_key = customer_id
product_key = product_id

After implementing SCD Type 2 for the customer dimension, the project introduced a real warehouse-level customer surrogate key in dim_customer_scd.

Example:

customer_key | customer_id | city     | valid_from | valid_to   | is_current
1            | 1           | Bursa    | 2025-01-01 | 2026-04-24 | false
2            | 1           | Istanbul | 2026-04-24 | null       | true

Here:

Column	Meaning
customer_id	Source system customer ID
customer_key	Warehouse-generated surrogate key
valid_from	Start time of the customer version
valid_to	End time of the customer version
is_current	Indicates the current active version

This allows the fact tables to connect to the correct historical customer version based on the order date.

SCD Type 2 Implementation

The project implements SCD Type 2 for the customer dimension using dbt snapshots.

Snapshot file:

snapshots/customers_snapshot.sql

The snapshot tracks changes in customer attributes using:

unique_key = customer_id
strategy = timestamp
updated_at = updated_at

dbt automatically creates metadata columns such as:

Column	Description
dbt_scd_id	Unique snapshot record identifier
dbt_updated_at	Timestamp used for change detection
dbt_valid_from	Start time of the record version
dbt_valid_to	End time of the record version

The final SCD customer dimension is created as:

gold.dim_customer_scd

This table includes:

customer_key
customer_id
customer attributes
valid_from
valid_to
is_current
Fact Tables and SCD Type 2 Join Logic

The fact tables are connected to the correct customer version using order date logic.

Join condition:

fact.customer_id = dim_customer_scd.customer_id
and fact.order_date >= dim_customer_scd.valid_from
and fact.order_date < coalesce(dim_customer_scd.valid_to, '9999-12-31')

This ensures that historical orders are linked to the customer attributes that were valid at the time of the order.

For example:

If a customer lived in Bursa when the order was placed, the order remains linked to the Bursa version even if the customer later moved to Istanbul.
Key Metrics


## Metric Mart

The project includes a daily metric mart that standardizes key e-commerce metrics for self-service analytics and reporting.

The metric mart is built on top of the Gold fact tables:

```text
fact_orders
fact_order_items
dim_date
        ↓
metrics

dbt tests are used to validate data quality and relational consistency.
The metric mart is also documented and tested with dbt. Tests ensure that daily metric rows have valid date keys, non-null metric values, and valid relationships with the date dimension.

Implemented tests include:

not_null
unique
accepted_values
relationships

Examples:

Customer keys must not be null.
Product keys must be unique.
Order statuses must be within accepted values.
Fact tables must reference valid dimension keys.
Payment statuses must be standardized.
Fact tables must connect to valid customer, product, and date dimensions.

These tests help ensure that the Gold layer is reliable for analytics and reporting.

Analytical Queries

The project includes analytical SQL queries under the analyses/ directory.

Analysis	Business Question
monthly_revenue.sql	How does revenue change by month?
revenue_by_category.sql	Which categories generate the most revenue?
top_customers.sql	Who are the highest-value customers?
average_order_value.sql	What is the average order value?
payment_method_performance.sql	How do payment methods perform?
city_revenue.sql	Which cities generate the most revenue?
Example Business Questions Answered

This data warehouse can answer questions such as:

What is the monthly revenue trend?
Which product categories generate the most revenue?
Who are the highest-value customers?
What is the average order value?
Which payment methods are used the most?
Which cities generate the most sales?
How many orders are paid, failed, refunded, or cancelled?
How can historical customer attribute changes be preserved in reporting?
dbt Documentation

dbt docs are used to generate model documentation and lineage.

Commands:

dbt docs generate
dbt docs serve

This makes it possible to trace final Gold models back to their Bronze source tables.

Example lineage:

bronze.order_items
        ↓
stg_order_items
        ↓
int_order_items_enriched
        ↓
fact_order_items

Customer SCD lineage:

bronze.customers
        ↓
stg_customers
        ↓
customers_snapshot
        ↓
dim_customer_scd
        ↓
fact_orders / fact_order_items
How to Run the Project
1. Start PostgreSQL with Docker
docker compose up -d
2. Create schemas
CREATE SCHEMA IF NOT EXISTS bronze;
CREATE SCHEMA IF NOT EXISTS silver;
CREATE SCHEMA IF NOT EXISTS gold;
CREATE SCHEMA IF NOT EXISTS snapshots;
3. Install dbt PostgreSQL adapter
pip install dbt-postgres
4. Check dbt connection
dbt debug
5. Run dbt models
dbt run
6. Run dbt snapshots
dbt snapshot
7. Run dbt tests
dbt test
8. Generate dbt documentation
dbt docs generate
dbt docs serve
Current Project Status

Completed:

PostgreSQL setup with Docker
Bronze layer raw tables
Sample e-commerce data generation
dbt source definitions
Silver staging models
Intermediate models
Gold star schema
dbt tests
Analytical SQL queries
dbt docs generation
SCD Type 2 customer dimension with dbt snapshots
Warehouse-level customer surrogate key generation
Fact tables connected to the correct customer version using order date logic
Future Improvements

Planned improvements:

Generate stronger hash-based surrogate keys using dbt utilities
Add incremental models for large fact tables
Add source freshness checks
Add a BI dashboard using Power BI
Move raw data loading to CSV seeds or an orchestration tool
Add orchestration with Airflow, Dagster, or n8n
Add data quality anomaly checks
Add CI/CD for dbt runs and tests
Add product SCD Type 2 tracking
Add returns and shipment fact tables


What I Learned
This project helped me practice:

Data warehouse design
ELT pipeline development
Medallion architecture
Star schema modeling
Fact and dimension design
Grain definition
Surrogate key design
SCD Type 2 implementation
dbt snapshots
dbt source and ref usage
dbt tests and documentation
Analytical SQL for business reporting
