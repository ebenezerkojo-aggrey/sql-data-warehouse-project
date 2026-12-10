# Data Catalogue: Gold Layer

## Introduction

This data catalogue documents the tables in the gold schema, which hold cleaned, analysis-ready sales data. The model follows a star schema: one fact table recording sales transactions, surrounded by two dimension tables that describe the products sold and the customers who bought them.

For each table, every column is listed with its data type and a brief description, including an example value.

Tables covered:

- `gold.facts_sales` – sales transactions (fact table)
- `gold.dim_products` – product details (dimension table)
- `gold.dim_customers` – customer details (dimension table)

## Table Relationships

The fact table connects to each dimension table through a surrogate key. Each relationship is many-to-one: many sales rows can refer to the same product or customer.

- `gold.facts_sales.product_key` → `gold.dim_products.product_key`: links each sale to the product sold.
- `gold.facts_sales.customer_key` → `gold.dim_customers.customer_key`: links each sale to the customer who bought it.

Joining the fact table to both dimensions allows analysis such as sales by product category, by customer country, or by order date.

## Table Definitions

### gold.facts_sales (Sales Facts)

| Column Name | Data Type | Description |
|---|---|---|
| `sales_number` | nvarchar(50) | Unique sales order identifier. *Example:* `SO43697` |
| `product_key` | int | Foreign key to `gold.dim_products`. *Example:* `310` |
| `customer_key` | int | Foreign key to `gold.dim_customers`. *Example:* `21768` |
| `order_date` | date | Date the order was placed. *Example:* `2023-12-29` |
| `shipping_date` | date | Date the order was shipped. *Example:* `2024-01-05` |
| `due_date` | date | Date payment or delivery was due. *Example:* `2024-01-10` |
| `sales_amount` | int | Total sale value (price × quantity). *Example:* `3578` |
| `quantity` | int | Number of units sold. *Example:* `2` |
| `price` | int | Price per unit. *Example:* `1789` |

### gold.dim_products (Product Dimension)

| Column Name | Data Type | Description |
|---|---|---|
| `product_key` | int | Surrogate key for the product. *Example:* `1` |
| `product_id` | int | Source system product ID. *Example:* `210` |
| `product_number` | nvarchar(50) | Product code or SKU. *Example:* `BK-R93R-62` |
| `product_name` | nvarchar(50) | Name of the product. *Example:* `Road-150 Red, 62` |
| `category_id` | nvarchar(50) | Identifier of the product category. *Example:* `CO_RF` |
| `category` | nvarchar(50) | Main product category. *Example:* `Bikes` |
| `subcategory` | nvarchar(50) | More specific product grouping. *Example:* `Road Bikes` |
| `maintenance` | nvarchar(50) | Whether the product requires maintenance. *Example:* `Yes` |
| `cost` | int | Cost of producing or acquiring the product. *Example:* `2171` |
| `product_line` | nvarchar(50) | Product line or series. *Example:* `Road` |
| `start_date` | date | Date the product became available. *Example:* `2013-07-01` |

### gold.dim_customers (Customer Dimension)

| Column Name | Data Type | Description |
|---|---|---|
| `customer_key` | int | Surrogate key for the customer. *Example:* `1` |
| `customer_id` | int | Source system customer ID. *Example:* `11000` |
| `customer_number` | varchar(50) | Customer code. *Example:* `AW00011000` |
| `first_name` | varchar(50) | Customer's first name. *Example:* `Jon` |
| `last_name` | varchar(50) | Customer's last name. *Example:* `Yang` |
| `country` | nvarchar(50) | Customer's country of residence. *Example:* `Australia` |
| `marital_status` | varchar(50) | Customer's marital status. *Example:* `Married` |
| `gender` | nvarchar(50) | Customer's gender. *Example:* `Male` |
| `birth_date` | date | Customer's date of birth. *Example:* `1971-10-06` |
| `create_date` | date | Date the customer record was created. *Example:* `2025-10-06` |
