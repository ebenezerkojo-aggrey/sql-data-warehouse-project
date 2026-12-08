-- =============================================
-- Data Warehouse Initialization Script
-- Purpose: Create database and schemas
-- =============================================

-- Switch to master database
USE master;
GO

-- Drop database if it already exists
IF EXISTS (
    SELECT 1
    FROM sys.databases
    WHERE name = 'DataWarehouse'
)
BEGIN
    -- Close existing connections and delete database
    ALTER DATABASE DataWarehouse
    SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

    DROP DATABASE DataWarehouse;
END;
GO

-- Create a fresh database
CREATE DATABASE DataWarehouse;
GO

-- Switch to DataWarehouse
USE DataWarehouse;
GO

-- Create Medallion Architecture schemas

-- Bronze: Raw data
CREATE SCHEMA bronze;
GO

-- Silver: Cleaned and transformed data
CREATE SCHEMA silver;
GO

-- Gold: Business-ready data for reporting
CREATE SCHEMA gold;
GO
