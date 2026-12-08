/*
===============================================================================
Stored Procedure : silver.load_silver
Layer            : Bronze -> Silver (Medallion Architecture)
Purpose          : Cleans, standardizes and loads data from the bronze layer
                   into the silver layer. Each table is truncated and reloaded.
Usage            : EXEC silver.load_silver;
===============================================================================
*/
CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @start_time datetime2,
            @end_time DATETIME2,
            @batch_start_time DATETIME2,
            @batch_end_time DATETIME2;

    BEGIN TRY
        SET @batch_start_time = getdate();

        PRINT '================================================';
        PRINT 'Loading Silver Layer';
        PRINT '================================================';

        ------------------------------------------------------------------
        -- CRM TABLES
        ------------------------------------------------------------------
        PRINT '------------------------------------------------';
        PRINT 'Loading CRM Tables';
        PRINT '------------------------------------------------';

        -- 1) crm_cust_info: trim names, decode marital status/gender,
        --    keep only the latest record per customer
        SET @start_time = getdate();
        PRINT '>> Truncating Table: silver.crm_cust_info';
        TRUNCATE TABLE silver.crm_cust_info;

        PRINT '>> Inserting Data Into: silver.crm_cust_info';
        INSERT INTO silver.crm_cust_info (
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
            TRIM(cst_firstname) AS cst_firstname,
            TRIM(cst_lastname)  AS cst_lastname,
            CASE WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
                 WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
                 ELSE 'unknown'
            END AS cst_marital_status,
            CASE WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
                 WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
                 ELSE 'others'
            END AS cst_gndr,
            cst_create_date
        FROM (
            SELECT *,
                   ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS flag
            FROM bronze.crm_cust_info
            WHERE cst_id IS NOT NULL
        ) AS m
        WHERE flag = 1;

        SET @end_time = getdate();
        PRINT '>> Rows Inserted: ' + CAST(@@ROWCOUNT AS NVARCHAR);
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(MILLISECOND, @start_time, @end_time) AS NVARCHAR) + ' ms';
        PRINT '>> -------------';

        -- 2) crm_prd_info: split product key into category/product key,
        --    default null cost to 0, decode product line, derive end date
        SET @start_time = getdate();
        PRINT '>> Truncating Table: silver.crm_prd_info';
        TRUNCATE TABLE silver.crm_prd_info;

        PRINT '>> Inserting Data Into: silver.crm_prd_info';
        INSERT INTO silver.crm_prd_info (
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
            REPLACE(LEFT(prd_key, 5), '-', '_') AS cat_id,
            SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key,
            TRIM(prd_nm) AS prd_nm,
            COALESCE(prd_cost, 0) AS prd_cost,
            CASE WHEN UPPER(TRIM(prd_line)) = 'M' THEN 'Mountain'
                 WHEN UPPER(TRIM(prd_line)) = 'R' THEN 'Road'
                 WHEN UPPER(TRIM(prd_line)) = 'S' THEN 'Other Sales'
                 WHEN UPPER(TRIM(prd_line)) = 'T' THEN 'Touring'
                 ELSE 'unknown'
            END AS prd_line,
            CAST(prd_start_dt AS DATE) AS prd_start_dt,
            DATEADD(DAY, -1,
                LEAD(CAST(prd_start_dt AS DATE)) OVER (PARTITION BY prd_key ORDER BY prd_start_dt)
            ) AS prd_end_dt
        FROM bronze.crm_prd_info;

        SET @end_time = getdate();
        PRINT '>> Rows Inserted: ' + CAST(@@ROWCOUNT AS NVARCHAR);
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(MILLISECOND, @start_time, @end_time) AS NVARCHAR) + ' ms';
        PRINT '>> -------------';

        -- 3) crm_sales_details: validate dates, recalculate invalid
        --    sales, quantity and price values
        SET @start_time = getdate();
        PRINT '>> Truncating Table: silver.crm_sales_details';
        TRUNCATE TABLE silver.crm_sales_details;

        PRINT '>> Inserting Data Into: silver.crm_sales_details';
        INSERT INTO silver.crm_sales_details (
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
            CASE WHEN LEN(sls_order_dt) != 8 OR sls_order_dt < 0 THEN NULL
                 ELSE TRY_CAST(TRY_CAST(sls_order_dt AS NVARCHAR) AS DATE) END AS sls_order_dt,
            CASE WHEN LEN(sls_ship_dt) != 8 OR sls_ship_dt < 0 THEN NULL
                 ELSE TRY_CAST(TRY_CAST(sls_ship_dt AS NVARCHAR) AS DATE) END AS sls_ship_dt,
            CASE WHEN LEN(sls_due_dt) != 8 OR sls_due_dt < 0 THEN NULL
                 ELSE TRY_CAST(TRY_CAST(sls_due_dt AS NVARCHAR) AS DATE) END AS sls_due_dt,
            CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != (sls_quantity * sls_price)
                 THEN ABS(sls_price) * sls_quantity
                 ELSE sls_sales END AS sls_sales,
            CASE WHEN sls_quantity IS NULL OR sls_quantity <= 0
                 THEN sls_sales / NULLIF(sls_price, 0)
                 ELSE sls_quantity END AS sls_quantity,
            CASE WHEN sls_price IS NULL OR sls_price <= 0
                 THEN sls_sales / NULLIF(sls_quantity, 0)
                 ELSE sls_price END AS sls_price
        FROM datawarehouse.bronze.crm_sales_details;

        SET @end_time = getdate();
        PRINT '>> Rows Inserted: ' + CAST(@@ROWCOUNT AS NVARCHAR);
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(MILLISECOND, @start_time, @end_time) AS NVARCHAR) + ' ms';
        PRINT '>> -------------';

        ------------------------------------------------------------------
        -- ERP TABLES
        ------------------------------------------------------------------
        PRINT '------------------------------------------------';
        PRINT 'Loading ERP Tables';
        PRINT '------------------------------------------------';

        -- 4) erp_cust_az12: normalize customer ID, validate birth date,
        --    standardize gender
        SET @start_time = getdate();
        PRINT '>> Truncating Table: silver.erp_cust_az12';
        TRUNCATE TABLE silver.erp_cust_az12;

        PRINT '>> Inserting Data Into: silver.erp_cust_az12';
        INSERT INTO silver.erp_cust_az12 (
                CID, 
                BDATE, 
                GEN)
        SELECT
            CASE WHEN LEN(cid) != 10 THEN UPPER(TRIM(SUBSTRING(cid, 4, LEN(cid))))
                 ELSE UPPER(TRIM(cid)) END AS CID,
            CASE WHEN LEN(bdate) != 10 OR bdate IS NULL OR bdate = GETDATE()
                      OR TRY_CONVERT(DATE, bdate) IS NULL THEN NULL
                 ELSE bdate END AS BDATE,
            CASE WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'
                 WHEN UPPER(TRIM(gen)) IN ('M', 'MALE')   THEN 'Male'
                 ELSE 'unknown' END AS GEN
        FROM datawarehouse.bronze.erp_cust_az12;

        SET @end_time = getdate();
        PRINT '>> Rows Inserted: ' + CAST(@@ROWCOUNT AS NVARCHAR);
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(MILLISECOND, @start_time, @end_time) AS NVARCHAR) + ' ms';
        PRINT '>> -------------';

        -- 5) erp_loc_a101: clean customer ID, standardize country names
        SET @start_time = getdate();
        PRINT '>> Truncating Table: silver.erp_loc_a101';
        TRUNCATE TABLE silver.erp_loc_a101;

        PRINT '>> Inserting Data Into: silver.erp_loc_a101';
        INSERT INTO silver.erp_loc_a101 (
            CID, 
            CNTRY)
        SELECT
            TRIM(REPLACE(cid, '-', '')) AS CID,
            CASE WHEN UPPER(TRIM(CNTRY)) IN ('DE', 'GERMANY') THEN 'Germany'
                 WHEN UPPER(TRIM(CNTRY)) IN ('USA', 'UNITED STATES', 'US') THEN 'USA'
                 WHEN UPPER(TRIM(CNTRY)) = 'AUSTRALIA' THEN 'Australia'
                 WHEN UPPER(TRIM(CNTRY)) = 'FRANCE' THEN 'France'
                 WHEN UPPER(TRIM(CNTRY)) = 'UNITED KINGDOM' THEN 'United Kingdom'
                 WHEN UPPER(TRIM(CNTRY)) = 'CANADA' THEN 'Canada'
                 WHEN CNTRY IS NULL OR TRIM(CNTRY) = '' THEN 'unknown'
                 ELSE UPPER(TRIM(CNTRY)) END AS CNTRY
        FROM datawarehouse.bronze.erp_loc_a101;

        SET @end_time = getdate();
        PRINT '>> Rows Inserted: ' + CAST(@@ROWCOUNT AS NVARCHAR);
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(MILLISECOND, @start_time, @end_time) AS NVARCHAR) + ' ms';
        PRINT '>> -------------';

        -- 6) erp_px_cat_giv2: trim text fields, standardize maintenance flag
        SET @start_time = getdate();
        PRINT '>> Truncating Table: silver.erp_px_cat_giv2';
        TRUNCATE TABLE silver.erp_px_cat_giv2;

        PRINT '>> Inserting Data Into: silver.erp_px_cat_giv2';
        INSERT INTO silver.erp_px_cat_giv2 (
            ID, 
            CAT, 
            SUBCAT,
            MAINTENANCE)
        SELECT
            TRIM(ID)     AS ID,
            TRIM(CAT)    AS CAT,
            TRIM(SUBCAT) AS SUBCAT,
            CASE WHEN UPPER(TRIM(MAINTENANCE)) LIKE 'Y%' THEN 'Yes'
                 WHEN UPPER(TRIM(MAINTENANCE)) LIKE 'N%' THEN 'No'
                 ELSE UPPER(TRIM(MAINTENANCE)) END AS MAINTENANCE
        FROM datawarehouse.bronze.erp_px_cat_giv2;

        SET @end_time = getdate();
        PRINT '>> Rows Inserted: ' + CAST(@@ROWCOUNT AS NVARCHAR);
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(MILLISECOND, @start_time, @end_time) AS NVARCHAR) + ' ms';
        PRINT '>> -------------';

        ------------------------------------------------------------------
        -- BATCH SUMMARY
        ------------------------------------------------------------------
        SET @batch_end_time = getdate();
        PRINT '================================================';
        PRINT 'Silver Layer Load Completed';
        PRINT '   - Total Batch Duration: ' + CAST(DATEDIFF(MILLISECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' ms';
        PRINT '================================================';
    END TRY
    BEGIN CATCH
        PRINT '================================================';
        PRINT 'ERROR OCCURRED DURING LOADING SILVER LAYER';
        PRINT 'Error Number  : ' + CAST(ERROR_NUMBER() AS NVARCHAR);
        PRINT 'Error Line    : ' + CAST(ERROR_LINE() AS NVARCHAR);
        PRINT 'Error Message : ' + ERROR_MESSAGE();
        PRINT '================================================';
        THROW;
    END CATCH
END;
GO



