/*
===============================================================================
Script:      Gold Layer Views
Purpose:     Creates the gold layer of the data warehouse. The gold layer holds
             business-ready data modelled as a star schema:
               - gold.dim_customers : customer dimension
               - gold.dim_products  : product dimension
               - gold.facts_sales   : sales fact table

Source:      Silver layer tables (CRM and ERP systems)
Usage:       Run the whole script. Views are created or updated in place.
Note:        gold.facts_sales depends on both dimension views, so the
             dimensions must be created first (the order below is required).
===============================================================================
*/


/*
===============================================================================
1. Customer Dimension: gold.dim_customers
   Combines CRM customer data with ERP birth date, gender and country.
===============================================================================
*/
CREATE OR ALTER VIEW gold.dim_customers AS
SELECT
    -- Surrogate key generated for use as the dimension's primary key
    ROW_NUMBER() OVER (ORDER BY ci.cst_id) AS customer_key,

    -- Customer identifiers and personal details (CRM)
    ci.cst_id                              AS customer_id,
    ci.cst_key                             AS customer_number,
    ci.cst_firstname                       AS first_name,
    ci.cst_lastname                        AS last_name,

    -- Country comes from the ERP location table
    cl.CNTRY                               AS country,
    ci.cst_marital_status                  AS marital_status,

    -- Gender: CRM is the primary source; fall back to ERP when CRM has no
    -- usable value, and default to 'unknown' if neither source has one
    CASE
        WHEN ci.cst_gndr <> 'others' THEN ci.cst_gndr
        ELSE COALESCE(ca.gen, 'unknown')
    END                                    AS gender,

    -- Birth date comes from the ERP customer table
    ca.BDATE                               AS birth_date,

    -- Date the customer record was created in the CRM
    ci.cst_create_date                     AS create_date
FROM silver.crm_cust_info AS ci

-- Add birth date and gender from the ERP customer table
LEFT JOIN silver.erp_cust_az12 AS ca
    ON ci.cst_key = ca.CID

-- Add country from the ERP location table
LEFT JOIN silver.erp_loc_a101 AS cl
    ON ci.cst_key = cl.CID;
GO


/*
===============================================================================
2. Product Dimension: gold.dim_products
   Combines CRM product data with ERP category information.
   Only current products are included (historical versions are excluded).
===============================================================================
*/
CREATE OR ALTER VIEW gold.dim_products AS
SELECT
    -- Surrogate key generated for use as the dimension's primary key
    ROW_NUMBER() OVER (ORDER BY pf.prd_id) AS product_key,

    -- Product identifiers and descriptive details (CRM)
    pf.prd_id                              AS product_id,
    pf.prd_key                             AS product_number,
    pf.prd_nm                              AS product_name,
    pf.cat_id                              AS category_id,

    -- Category details come from the ERP category table
    pg.CAT                                 AS category,
    pg.SUBCAT                              AS subcategory,
    pg.MAINTENANCE                         AS maintenance,

    -- Cost, product line and the date the product became available
    pf.prd_cost                            AS cost,
    pf.prd_line                            AS product_line,
    pf.prd_start_dt                        AS start_date
FROM silver.crm_prd_info AS pf

-- Add category, subcategory and maintenance details
LEFT JOIN silver.erp_px_cat_giv2 AS pg
    ON pf.cat_id = pg.ID

-- Keep current products only: an empty end date means the product is active
WHERE pf.prd_end_dt IS NULL;
GO


/*
===============================================================================
3. Sales Fact Table: gold.facts_sales
   Sales transactions linked to the product and customer dimensions through
   their surrogate keys.
===============================================================================
*/
CREATE OR ALTER VIEW gold.facts_sales AS
SELECT
    -- Order identifier
    sd.sls_ord_num      AS sales_number,

    -- Surrogate keys that link each sale to the dimensions
    gp.product_key      AS product_key,
    gc.customer_key     AS customer_key,

    -- Order lifecycle dates
    sd.sls_order_dt     AS order_date,
    sd.sls_ship_dt      AS shipping_date,
    sd.sls_due_dt       AS due_date,

    -- Sales measures
    sd.sls_sales        AS sales_amount,
    sd.sls_quantity     AS quantity,
    sd.sls_price        AS price
FROM silver.crm_sales_details AS sd

-- Look up the product surrogate key using the product number
LEFT JOIN gold.dim_products AS gp
    ON sd.sls_prd_key = gp.product_number

-- Look up the customer surrogate key using the customer ID
LEFT JOIN gold.dim_customers AS gc
    ON sd.sls_cust_id = gc.customer_id;
GO
