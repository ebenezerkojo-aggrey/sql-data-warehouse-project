/*
===============================================================================
Stored Procedure: bronze.load_bronze
===============================================================================
Purpose:
    Loads raw data from the CRM and ERP source CSV files into the bronze layer.
    - Truncates each bronze table before loading (full refresh).
    - Loads data using BULK INSERT.
    - Prints progress messages and load duration for each table.
    - Catches and reports errors.

Usage:
    EXEC bronze.load_bronze;
===============================================================================
*/

CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
    -- Variables used to track load times (per table and for the whole batch)
    DECLARE @start_time DATETIME, @end_time DATETIME,
            @batch_start_time DATETIME, @batch_end_time DATETIME;

    BEGIN TRY
        SET @batch_start_time = GETDATE();

        PRINT '====================================================================================';
        PRINT 'Loading Bronze Layer';
        PRINT '====================================================================================';

        -- =====================================================================
        -- CRM Tables
        -- =====================================================================
        PRINT '------------------------------------------------------------------------------------';
        PRINT 'Loading CRM Tables';
        PRINT '------------------------------------------------------------------------------------';

        -- Customer information
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.crm_cust_info';
        TRUNCATE TABLE bronze.crm_cust_info;

        PRINT '>> Inserting Data Into: bronze.crm_cust_info';
        BULK INSERT bronze.crm_cust_info
        FROM 'C:\Users\EBEN\Desktop\DATA ANALYSIS WITH ALEX\PROJECT\source_crm\cust_info.csv'
        WITH (
            FIRSTROW = 2,            -- Skip the header row
            FIELDTERMINATOR = ',',   -- CSV delimiter
            TABLOCK                  -- Table lock for faster loading
        );
        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS VARCHAR) + ' seconds';
        PRINT '------------------------------------------------------------------------------------';

        -- Product information
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.crm_prd_info';
        TRUNCATE TABLE bronze.crm_prd_info;

        PRINT '>> Inserting Data Into: bronze.crm_prd_info';
        BULK INSERT bronze.crm_prd_info
        FROM 'C:\Users\EBEN\Desktop\DATA ANALYSIS WITH ALEX\PROJECT\source_crm\prd_info.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );
        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS VARCHAR) + ' seconds';
        PRINT '------------------------------------------------------------------------------------';

        -- Sales transaction details
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.crm_sales_details';
        TRUNCATE TABLE bronze.crm_sales_details;

        PRINT '>> Inserting Data Into: bronze.crm_sales_details';
        BULK INSERT bronze.crm_sales_details
        FROM 'C:\Users\EBEN\Desktop\DATA ANALYSIS WITH ALEX\PROJECT\source_crm\sales_details.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );
        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS VARCHAR) + ' seconds';
        PRINT '------------------------------------------------------------------------------------';

        -- =====================================================================
        -- ERP Tables
        -- =====================================================================
        PRINT '------------------------------------------------------------------------------------';
        PRINT 'Loading ERP Tables';
        PRINT '------------------------------------------------------------------------------------';

        -- Customer birthdate and gender
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.erp_cust_az12';
        TRUNCATE TABLE bronze.erp_cust_az12;

        PRINT '>> Inserting Data Into: bronze.erp_cust_az12';
        BULK INSERT bronze.erp_cust_az12
        FROM 'C:\Users\EBEN\Desktop\DATA ANALYSIS WITH ALEX\PROJECT\source_erp\CUST_AZ12.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );
        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS VARCHAR) + ' seconds';
        PRINT '------------------------------------------------------------------------------------';

        -- Customer location (country)
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.erp_loc_a101';
        TRUNCATE TABLE bronze.erp_loc_a101;

        PRINT '>> Inserting Data Into: bronze.erp_loc_a101';
        BULK INSERT bronze.erp_loc_a101
        FROM 'C:\Users\EBEN\Desktop\DATA ANALYSIS WITH ALEX\PROJECT\source_erp\loc_a101.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );
        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS VARCHAR) + ' seconds';
        PRINT '------------------------------------------------------------------------------------';

        -- Product categories and subcategories
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.erp_px_cat_giv2';
        TRUNCATE TABLE bronze.erp_px_cat_giv2;

        PRINT '>> Inserting Data Into: bronze.erp_px_cat_giv2';
        BULK INSERT bronze.erp_px_cat_giv2
        FROM 'C:\Users\EBEN\Desktop\DATA ANALYSIS WITH ALEX\PROJECT\source_erp\PX_CAT_G1V2.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );
        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS VARCHAR) + ' seconds';
        PRINT '------------------------------------------------------------------------------------';

        -- =====================================================================
        -- Batch Summary
        -- =====================================================================
        SET @batch_end_time = GETDATE();
        PRINT '====================================================================================';
        PRINT 'Bronze Layer Load Completed Successfully';
        PRINT '   - Total Batch Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS VARCHAR) + ' seconds';
        PRINT '====================================================================================';
    END TRY

    -- =========================================================================
    -- Error Handling: report what went wrong and where
    -- =========================================================================
    BEGIN CATCH
        PRINT '====================================================================================';
        PRINT 'Error Occurred During Loading Bronze Layer';
        PRINT 'Error Message : ' + ERROR_MESSAGE();
        PRINT 'Error Number  : ' + CAST(ERROR_NUMBER() AS VARCHAR);
        PRINT 'Error Line    : ' + CAST(ERROR_LINE() AS VARCHAR);
        PRINT '====================================================================================';
    END CATCH
END;
