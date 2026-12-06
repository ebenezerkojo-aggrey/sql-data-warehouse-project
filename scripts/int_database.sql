/*
================================================================================
Project: Data Warehouse
Purpose: Create and initialize a fresh DataWarehouse database.
         Create the Bronze, Silver, and Gold schemas for the data warehouse
         architecture.
Database Platform: Microsoft SQL Server
================================================================================
*/

-- ============================================================================
-- STEP 1: Switch to the master database
-- ============================================================================
-- The master database stores system-level information about the SQL Server
-- instance. We use it because we cannot drop a database while our current
-- session is connected to that database.

USE master;
GO


-- ============================================================================
-- STEP 2: Check whether the DataWarehouse database already exists
-- ============================================================================
-- sys.databases contains information about all databases on the SQL Server
-- instance.
-- IF EXISTS checks whether DataWarehouse is already present.
-- If it exists, the database will be deleted before a fresh one is created.

IF EXISTS (
    SELECT 1
    FROM sys.databases
    WHERE name = 'DataWarehouse'
)
BEGIN
    -- Restrict database access to a single connection.
    -- ROLLBACK IMMEDIATE terminates existing connections and rolls back
    -- their active transactions.

    ALTER DATABASE DataWarehouse
    SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

    -- Delete the existing DataWarehouse database and all its contents.

    DROP DATABASE DataWarehouse;
END;
GO


-- ============================================================================
-- STEP 3: Create a fresh DataWarehouse database
-- ============================================================================

CREATE DATABASE DataWarehouse;
GO


-- ============================================================================
-- STEP 4: Switch to the newly created database
-- ============================================================================
-- All subsequent database objects will be created inside DataWarehouse.

USE DataWarehouse;
GO


-- ============================================================================
-- STEP 5: Create the Bronze, Silver, and Gold schemas
-- ============================================================================
-- These schemas represent the three layers of the Medallion Architecture.
--
-- BRONZE: Stores raw data ingested from source systems.
-- SILVER: Stores cleaned, validated, and transformed data.
-- GOLD:   Stores business-ready data prepared for reporting and analytics.

CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO

CREATE SCHEMA gold;
GO
