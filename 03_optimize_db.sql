-- Phase 3: The "War Room" Optimization
-- Apply these indexes to fix table scans and improve execution plans.

USE PerformanceWarRoom;
GO

PRINT 'Applying Indexes...';

-- 1. Index Tuning: Clustered Index on Primary Keys
-- This physically orders the data on disk by ID (good for seeks).
ALTER TABLE Customers ADD CONSTRAINT PK_Customers 
PRIMARY KEY CLUSTERED (CustomerID);

ALTER TABLE Orders ADD CONSTRAINT PK_Orders 
PRIMARY KEY CLUSTERED (OrderID);

-- 2. Index Tuning: Non-Clustered Indexes on Foreign Keys
-- This speeds up JOINs dramatically (from Hash Match -> Nested Loop/Merge Join).
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID 
ON Orders(CustomerID);

-- 3. Optimization for Sorting (ORDER BY JoinDate)
-- Adding an index on the sort column helps avoid expensive sort operations.
CREATE NONCLUSTERED INDEX IX_Customers_JoinDate 
ON Customers(JoinDate) INCLUDE (Name); 
-- Including Name covers the SELECT in our optimized query.

-- 4. Covering Indexes (Index Seek vs Table Scan)
-- Create an index that covers the query's WHERE clause and SELECT columns.
-- Note: 'Details' is NVARCHAR(MAX) so it cannot be a key column in a standard index, 
-- but we can verify if we can index a prefix or use Full-Text. 
-- For this exercise, we'll assume standard index limits might apply, but let's try indexing 
-- a truncated version or just creating an index on other columns to cover the query.

-- However, since Details is used in WHERE with LIKE, standard B-Tree index only helps if prefix search.
-- Let's create an index assuming we switch to prefix search.
-- We can't index NVARCHAR(MAX) directly as a key if > 900 bytes, but let's assume valid data length.
-- Actually, let's create a computed column or just index OrderDate/Total if used.

-- Better Strategy: Covering Index for the rest of the columns to avoid Key Lookups.
CREATE NONCLUSTERED INDEX IX_Orders_Covering 
ON Orders(CustomerID) INCLUDE (OrderDate, Total, Status);

PRINT 'Indexes Applied Successfully.';
