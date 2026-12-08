* ============================================================
   1. silver.crm_cust_info
   Purpose: Load customers, keeping only the latest record per
            customer ID and standardizing marital status and gender.
   ============================================================ */
TRUNCATE TABLE silver.crm_cust_info;

INSERT INTO silver.crm_cust_info
(
    cst_id,
    cst_key,
    cst_firstname,
    cst_lastname,
    cst_marital_status,
    cst_gndr,
    cst_create_date
)
SELECT
    cst_id,
    cst_key,
    TRIM(cst_firstname) AS cst_firstname,   -- Remove leading/trailing spaces
    TRIM(cst_lastname)  AS cst_lastname,
    -- Decode marital status codes
    CASE
        WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
        WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
        ELSE 'Unknown'
    END AS cst_marital_status,
    -- Decode gender codes
    CASE
        WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
        WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
        ELSE 'Others'
    END AS cst_gndr,
    cst_create_date
FROM
(
    -- Rank records per customer, newest first
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS flag
    FROM bronze.crm_cust_info
    WHERE cst_id IS NOT NULL                -- Exclude records without a customer ID
) AS ranked_customers
WHERE flag = 1;                             -- Keep the latest record only


/* ============================================================
   2. silver.crm_prd_info
   Purpose: Load products, splitting the product key into category
            ID and product key, decoding product line, and deriving
            the end date from the next start date.
   ============================================================ */
TRUNCATE TABLE silver.crm_prd_info;

INSERT INTO silver.crm_prd_info
(
    prd_id,
    cat_id,
    prd_key,
    prd_nm,
    prd_cost,
    prd_line,
    prd_start_dt,
    prd_end_dt
)
SELECT
    prd_id,
    REPLACE(LEFT(prd_key, 5), '-', '_')         AS cat_id,      -- First 5 characters = category ID
    SUBSTRING(prd_key, 7, LEN(prd_key))         AS prd_key,     -- Remainder = product key
    TRIM(prd_nm)                                AS prd_nm,
    COALESCE(prd_cost, 0)                       AS prd_cost,    -- Replace NULL cost with 0
    -- Decode product line codes
    CASE
        WHEN UPPER(TRIM(prd_line)) = 'M' THEN 'Mountain'
        WHEN UPPER(TRIM(prd_line)) = 'R' THEN 'Road'
        WHEN UPPER(TRIM(prd_line)) = 'S' THEN 'Other Sales'
        WHEN UPPER(TRIM(prd_line)) = 'T' THEN 'Touring'
        ELSE 'Unknown'
    END AS prd_line,
    CAST(prd_start_dt AS DATE)                  AS prd_start_dt,
    -- End date = day before the next version's start date
    DATEADD(
        DAY, -1,
        LEAD(CAST(prd_start_dt AS DATE)) OVER (PARTITION BY prd_key ORDER BY prd_start_dt)
    ) AS prd_end_dt
FROM bronze.crm_prd_info;


/* ============================================================
   3. silver.crm_sales_details
   Purpose: Load sales, converting integer dates to DATE and
            correcting invalid sales, quantity and price values.
   ============================================================ */
TRUNCATE TABLE silver.crm_sales_details;

INSERT INTO silver.crm_sales_details
(
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
    sls_order_dt,
    sls_ship_dt,
    sls_due_dt,
    sls_sales,
    sls_quantity,
    sls_price
)
SELECT
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
    -- Dates: valid only if 8 digits (YYYYMMDD) and positive; otherwise NULL
    CASE
        WHEN LEN(sls_order_dt) != 8 OR sls_order_dt < 0 THEN NULL
        ELSE TRY_CAST(TRY_CAST(sls_order_dt AS NVARCHAR) AS DATE)
    END AS sls_order_dt,
    CASE
        WHEN LEN(sls_ship_dt) != 8 OR sls_ship_dt < 0 THEN NULL
        ELSE TRY_CAST(TRY_CAST(sls_ship_dt AS NVARCHAR) AS DATE)
    END AS sls_ship_dt,
    CASE
        WHEN LEN(sls_due_dt) != 8 OR sls_due_dt < 0 THEN NULL
        ELSE TRY_CAST(TRY_CAST(sls_due_dt AS NVARCHAR) AS DATE)
    END AS sls_due_dt,
    -- Sales: recalculate as quantity * price when missing, invalid or inconsistent
    CASE
        WHEN sls_sales IS NULL
          OR sls_sales <= 0
          OR sls_sales != (sls_quantity * sls_price)
            THEN ABS(sls_price) * sls_quantity
        ELSE sls_sales
    END AS sls_sales,
    -- Quantity: derive from sales / price when missing or invalid
    CASE
        WHEN sls_quantity IS NULL OR sls_quantity <= 0
            THEN sls_sales / NULLIF(sls_price, 0)
        ELSE sls_quantity
    END AS sls_quantity,
    -- Price: derive from sales / quantity when missing or invalid
    CASE
        WHEN sls_price IS NULL OR sls_price <= 0
            THEN sls_sales / NULLIF(sls_quantity, 0)
        ELSE sls_price
    END AS sls_price
FROM bronze.crm_sales_details;


/* ============================================================
   4. silver.erp_cust_az12
   Purpose: Load ERP customer data, cleaning the customer ID,
            nulling invalid birth dates and standardizing gender.
   ============================================================ */
TRUNCATE TABLE silver.erp_cust_az12;

INSERT INTO silver.erp_cust_az12
(
    CID,
    BDATE,
    GEN
)
SELECT
    -- Strip the prefix (first 3 characters) when the ID is not 10 characters long
    CASE
        WHEN LEN(cid) != 10 THEN UPPER(TRIM(SUBSTRING(cid, 4, LEN(cid))))
        ELSE UPPER(TRIM(cid))
    END AS CID,
    -- Birth date: NULL if malformed, missing or not a valid date
    CASE
        WHEN LEN(bdate) != 10
          OR bdate IS NULL
          OR bdate = GETDATE()
          OR TRY_CONVERT(DATE, bdate) IS NULL
            THEN NULL
        ELSE bdate
    END AS BDATE,
    -- Standardize gender values
    CASE
        WHEN UPPER(TRIM(gen)) IN ('F', 'Female') THEN 'Female'
        WHEN UPPER(TRIM(gen)) IN ('M', 'Male')   THEN 'Male'
        ELSE 'Unknown'
    END AS GEN
FROM bronze.erp_cust_az12;


/* ============================================================
   5. silver.erp_loc_a101
   Purpose: Load customer locations, removing hyphens from the
            customer ID and standardizing country names.
   ============================================================ */
TRUNCATE TABLE silver.erp_loc_a101;

INSERT INTO silver.erp_loc_a101
(
    CID,
    CNTRY
)
SELECT
    TRIM(REPLACE(cid, '-', '')) AS CID,     -- Remove hyphens to match other tables' customer IDs
    -- Map country variants to a standard name
    CASE
        WHEN UPPER(CNTRY) IN ('De', 'Germany')                         THEN 'Germany'
        WHEN UPPER(TRIM(CNTRY)) IN ('USA', 'United States', 'US')      THEN 'USA'
        WHEN UPPER(TRIM(CNTRY)) = 'Australia'                          THEN 'Australia'
        WHEN UPPER(TRIM(CNTRY)) = 'France'                             THEN 'France'
        WHEN UPPER(TRIM(CNTRY)) = 'United Kingdom'                     THEN 'United Kingdom'
        WHEN UPPER(TRIM(CNTRY)) = 'Canada'                             THEN 'Canada'
        WHEN UPPER(TRIM(CNTRY)) IS NULL OR UPPER(TRIM(CNTRY)) = ''     THEN 'Unknown'
        ELSE UPPER(TRIM(CNTRY))
    END AS CNTRY
FROM bronze.erp_loc_a101;


/* ============================================================
   6. silver.erp_px_cat_giv2
   Purpose: Load product categories, trimming text fields and
            standardizing the maintenance flag to Yes/No.
   ============================================================ */
TRUNCATE TABLE silver.erp_px_cat_giv2;

INSERT INTO silver.erp_px_cat_giv2
(
    ID,
    CAT,
    SUBCAT,
    MAINTENANCE
)
SELECT
    TRIM(ID)     AS ID,
    TRIM(CAT)    AS CAT,
    TRIM(SUBCAT) AS SUBCAT,
    -- Standardize maintenance flag to Yes/No
    CASE
        WHEN UPPER(TRIM(MAINTENANCE)) LIKE 'Y%' THEN 'Yes'
        WHEN UPPER(TRIM(MAINTENANCE)) LIKE 'N%' THEN 'No'
        ELSE UPPER(TRIM(MAINTENANCE))
    END AS MAINTENANCE
FROM bronze.erp_px_cat_giv2;
