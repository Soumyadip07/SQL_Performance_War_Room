-- Phase 1: The Bottleneck Environment
-- Run this script to create the unoptimized database schema.

-- 1. Create Database
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'PerformanceWarRoom')
BEGIN
    CREATE DATABASE PerformanceWarRoom;
END
GO

USE PerformanceWarRoom;
GO

-- 2. Create Tables with Intentional Bad Design
-- No Primary Keys, No Foreign Keys, No Indexes
-- Inefficient Data Types (NVARCHAR(MAX))

IF OBJECT_ID('Orders', 'U') IS NOT NULL DROP TABLE Orders;
IF OBJECT_ID('Customers', 'U') IS NOT NULL DROP TABLE Customers;

CREATE TABLE Customers (
    CustomerID INT,             -- Should be PK, but omitted
    Name NVARCHAR(MAX),         -- Inefficient space usage
    Email NVARCHAR(MAX),
    Address NVARCHAR(MAX),
    JoinDate DATETIME
);

CREATE TABLE Orders (
    OrderID INT,                -- Should be PK, but omitted
    CustomerID INT,             -- Should be FK, but omitted
    OrderDate DATETIME,
    Details NVARCHAR(MAX),      -- Large text field
    Total DECIMAL(18, 2),
    Status NVARCHAR(MAX)
);

-- 3. Data Loading Instructions
-- If you generated the CSV files using the Python script, you can bulk insert them.
-- Update the path below to the location of your CSV files.

/*
BULK INSERT Customers
FROM 'D:\projects\agoda projects\sql project\customers.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2
);

BULK INSERT Orders
FROM 'D:\projects\agoda projects\sql project\orders.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2
);
*/
