USE master;
GO

IF DB_ID('RetailAnalytics') IS NOT NULL
BEGIN
    ALTER DATABASE RetailAnalytics
    SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

    DROP DATABASE RetailAnalytics;
END;
GO

CREATE DATABASE RetailAnalytics;
GO

USE RetailAnalytics;
GO
Understanding the important commands
Command	Purpose
DROP DATABASE	Deletes the database
IF EXISTS	Checks whether the database exists before deleting
DB_ID()	Returns the database ID if it exists
SINGLE_USER	Allows only one connection
ROLLBACK IMMEDIATE	Terminates other connections and rolls back their active transactions
CREATE DATABASE	Creates a new database
USE	Switches to the specified database
Important
 ROLLBACK IMMEDIATE can terminate other users' work and discard uncommitted transactions. Dropping a database permanently deletes its data unless you have a backup.

My recommendation: Learn the combined script in section 4. It is a useful SQL Server administration technique when rebuilding your retail analytics practice database.

if exists (select 1 from sales.customer)
begin
alter table sales.customers
set single_user with rollback immediate;
drop table sales.customers
end
is this a correct syntax
Not quite. You're mixing up two different SQL Server operations: dropping a table and changing a database's access mode.

Let's break down your script.
1. Your original script
IF EXISTS (SELECT 1 FROM sales.customer)
BEGIN
    ALTER TABLE sales.customers
    SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

    DROP TABLE sales.customers;
END
There are three issues:
1. ALTER TABLE does not support SET SINGLE_USER.
2. SET SINGLE_USER applies to a database, not a table.
3. You use sales.customer in the IF statement but sales.customers in the DROP statement. The table names should match.
2. Correct syntax to drop a table if it exists
If your intention is simply to delete the Customers table, use:
IF OBJECT_ID('sales.Customers', 'U') IS NOT NULL
BEGIN
    DROP TABLE sales.Customers;
END;
An even shorter approach:
DROP TABLE IF EXISTS sales.Customers;
Recommended
3. Understanding the difference
Command	What it does
DROP TABLE	Deletes a table and its data
ALTER TABLE	Changes a table's structure
SINGLE_USER	Restricts database connections to one user
ROLLBACK IMMEDIATE	Terminates other connections and rolls back active transactions
4. One important lesson
You don't need SINGLE_USER WITH ROLLBACK IMMEDIATE to drop an ordinary table.

However, if you want to drop an entire database, that is when you might use:
USE master;
GO

ALTER DATABASE RetailAnalytics
SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO

DROP DATABASE RetailAnalytics;
GO
Practical question: Can you explain why OBJECT_ID('sales.Customers', 'U') is used instead of SELECT 1 FROM sales.Customers?

Understanding this distinction will help you write better SQL Server scripts.

i dont understand
No problem! 😂 Let's slow down. I want you to understand the logic, not just memorise the syntax.

Let's assume you have a table called sales.Customers in your RetailAnalytics database.

You want SQL Server to do this:

"If the Customers table exists, delete it. If it doesn't exist, do nothing."
Step 1: Understanding IF EXISTS
You wrote:
IF EXISTS (SELECT 1 FROM sales.Customers)
What does this mean?
- IF EXISTS checks whether a condition is true.
- SELECT 1 FROM sales.Customers checks whether the table contains at least one row.
- If the table has at least one row, the condition is true.
But there is a problem: what if the table exists but contains zero rows?

SQL Server will return FALSE, even though the table exists!
Step 2: The better approach: OBJECT_ID
IF OBJECT_ID('sales.Customers', 'U') IS NOT NULL
Let's break it down:
Part	Meaning
OBJECT_ID()	Checks for the ID of a database object
'sales.Customers'	Specifies the table
'U'	Means user-defined table
IS NOT NULL	Checks that the table exists
In simple English:

"If SQL Server can find the Customers table, proceed."
Step 3: Delete the table
IF OBJECT_ID('sales.Customers', 'U') IS NOT NULL
BEGIN
    DROP TABLE sales.Customers;
END;
You can also write the same thing more simply:
DROP TABLE IF EXISTS sales.Customers;
Step 4: Let's understand your original mistake
You wrote:
ALTER TABLE sales.Customers
SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
The problem is that SINGLE_USER is a database setting, not a table setting.

Think about it this way:
- A database is like a house.
- A table is like a room inside the house.
- SINGLE_USER controls who can enter the house, not who can enter one particular room.
Let's test your understanding
Suppose the sales.Customers table exists but contains zero records.

What happens when you execute:
IF EXISTS (SELECT 1 FROM sales.Customers)
BEGIN
    DROP TABLE sales.Customers;
END;
Choose the correct answer:
A. The table will not be deleted.
B. The table will be deleted.
C. SQL Server will delete the database.
Check my answer
Take your time. This distinction is important in SQL Server.

so can i write then drop database if exists 'datawarehouse'
Almost correct! You have the right idea, but there is one small syntax mistake.

In SQL Server, write:
DROP DATABASE IF EXISTS DataWarehouse;
Do not put the database name in single quotation marks.
Why?
- DROP DATABASE IF EXISTS tells SQL Server to delete the database only if it exists.
- DataWarehouse is the database name.
- The semicolon ends the statement.
Complete example
USE master;
GO

DROP DATABASE IF EXISTS DataWarehouse;
GO

CREATE DATABASE DataWarehouse;
GO

USE DataWarehouse;
GO
This script:
1. Switches to the master database.
2. Checks whether DataWarehouse exists.
3. Deletes it if it exists.
4. Creates a fresh DataWarehouse.
5. Switches into the new database.
Remember: This deletes all existing tables and data inside DataWarehouse.

so why do i have to include alter database datawarehouse. set single_user rollback immediate;
drop database datawarehouse if i can only write

drop database if exists datawarehouse;
Excellent question! This is where you need to understand the difference between checking whether a database exists and checking whether a database is currently in use.

They are two different problems.
1. What does this command do?
DROP DATABASE IF EXISTS DataWarehouse;
It tells SQL Server:

"If DataWarehouse exists, delete it. If it doesn't exist, don't do anything."

However, it does not tell SQL Server to close existing connections to the database.
2. Why do we use SINGLE_USER WITH ROLLBACK IMMEDIATE?
Consider this situation:
- You have a database called DataWarehouse.
- You have opened it in SSMS.
- Another query window is also connected to it.
- You try to drop the database.
SQL Server may return:

Msg 3702: Cannot drop database because it is currently in use.

This is where the following commands become useful:
ALTER DATABASE DataWarehouse
SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
Let's break it down:
Command	What it does
ALTER DATABASE	Changes database settings
SINGLE_USER	Restricts the database to one connection
WITH ROLLBACK IMMEDIATE	Terminates existing connections and rolls back their active transactions
3. So which one should you use?
Situation A: Database is not in use

You can simply write:
DROP DATABASE IF EXISTS DataWarehouse;
Situation B: Database might be in use

Use:
USE master;
GO

IF DB_ID('DataWarehouse') IS NOT NULL
BEGIN
    ALTER DATABASE DataWarehouse
    SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

    DROP DATABASE DataWarehouse;
END;
GO
4. The most important distinction
Think of it this way:
- IF EXISTS checks whether the database exists.
- SINGLE_USER helps deal with existing connections.
- ROLLBACK IMMEDIATE terminates those connections immediately.
They solve different problems.

My advice: For your SQL Server practice, start with DROP DATABASE IF EXISTS. If you encounter error 3702, use the second approach.

One more thing: SINGLE_USER does not guarantee that your own SSMS connection gets the single-user slot if other background connections are competing for it. Always execute the script from master and be aware of other connections.

so to be safe i have to go with this one

use master;
go
if exists(select 1 from sys.databases where name ='datawarehouse')
begin
alter database datawarehouse
set single_user rollback immediate;
drop database datawarehouse;
end
drop database datawarehouse
You're very close! Your logic is correct, but there are two things to fix in your script.
1. Your corrected script
USE master;
GO

IF EXISTS (
    SELECT 1
    FROM sys.databases
    WHERE name = 'DataWarehouse'
)
BEGIN
    ALTER DATABASE DataWarehouse
    SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

    DROP DATABASE DataWarehouse;
END;
GO
2. What were the mistakes?
Mistake 1:

You wrote:
SET SINGLE_USER ROLLBACK IMMEDIATE;
Correct syntax:
SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
You forgot the WITH keyword.

Mistake 2:

At the end, you wrote:
DROP DATABASE DataWarehouse;
You don't need this additional statement because you already dropped the database inside your BEGIN...END block.

If you leave it there, SQL Server will attempt to drop the database again.
3. Understanding your final script
Step	What happens
USE master	Switches to the master database
IF EXISTS	Checks whether DataWarehouse exists
sys.databases	Contains information about databases on the SQL Server instance
SINGLE_USER	Restricts access to one connection
ROLLBACK IMMEDIATE	Terminates existing connections
DROP DATABASE	Deletes the database
4. My recommendation
You can use this script whenever you want to safely rebuild your practice database, provided you understand that it terminates other connections and rolls back active transactions.

To recreate it, add:
CREATE DATABASE DataWarehouse;
GO

USE DataWarehouse;
GO
One question to test your understanding:

Why do we use USE master before dropping DataWarehouse, rather than using USE DataWarehouse?

Think about it before answering. 😊

master is the default database which allows you to work on other databases.
when you switch to master, the datawarehouse becomes free to drop
Excellent! You're getting it. 👏

Your explanation is largely correct. Let me refine one small detail.

1. What is master?

master is a system database in SQL Server. It stores important information about the SQL Server instance, including database metadata and configuration.

It is not necessarily the default database for every user, but it is a convenient place to execute database administration commands.

2. Why switch to master?

When you execute:
USE DataWarehouse;
Your query session is connected to DataWarehouse.

If you then try to drop DataWarehouse, SQL Server won't allow you to drop the database you're currently using.

But when you execute:
USE master;
GO
Your session switches to master, so it is no longer connected to DataWarehouse.

Important: Other connections may still be using DataWarehouse. That's why we sometimes need:
ALTER DATABASE DataWarehouse
SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
Remember this principle
- USE master moves your current session away from the target database.
- SINGLE_USER WITH ROLLBACK IMMEDIATE deals with other existing connections.
- DROP DATABASE deletes the database.
You're beginning to understand SQL Server database administration, not just SQL queries!

Keep asking why a command works. That's how you become a good data analyst. 😊

so the correct command is .
use master; go
if exists(select 1 from sys.databases where name ='datawarehouse')
begin
alter database datawarehouse
set single_user with rollback immediate;
drop database datawarehouse;
end
go
create database datawarehouse;
Yes! Excellent. Your script is now syntactically correct. You have understood the logic. 👏

Here is your final, neatly formatted version:
USE master;
GO

IF EXISTS (
    SELECT 1
    FROM sys.databases
    WHERE name = 'DataWarehouse'
)
BEGIN
    ALTER DATABASE DataWarehouse
    SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

    DROP DATABASE DataWarehouse;
END;
GO

CREATE DATABASE DataWarehouse;
GO

USE DataWarehouse;
GO
What your script does
1. USE master – moves your current connection to the master database.
2. IF EXISTS – checks whether DataWarehouse exists.
3. SINGLE_USER WITH ROLLBACK IMMEDIATE – terminates existing connections and rolls back active transactions.
4. DROP DATABASE – deletes the existing database.
5. CREATE DATABASE – creates a fresh database.
6. USE DataWarehouse – switches into your newly created database.
Correct
 You can use this as your database-reset script.

One important warning: This will permanently remove the existing database and its data unless you have a backup.

Keep this script handy for your SQL Server practice projects!

add comments to my script so i can save in my github repository

use master;
go
if exists(select 1 from sys.databases where name ='datawarehouse')
begin
alter database datawarehouse
set single_user with rollback immediate;
drop database DataWarehouse
end;
go
create database datawarehouse;
go
use DataWarehouse;
go
create schema bronze;
go
create schema silver;
go
create schema gold;
go
Here is your SQL Server script with professional comments. I've kept your original structure and added explanations so that anyone viewing your GitHub repository can understand the purpose of each section.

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


-- ============================================================================
-- END OF DATABASE INITIALIZATION SCRIPT
-- ============================================================================
