-- Phase 2: The Benchmarking
-- Run this script to measure the baseline performance (3-5 runs recommended).

USE PerformanceWarRoom;
GO

-- Enable performance metrics
SET STATISTICS TIME ON;
SET STATISTICS IO ON;

PRINT 'Starting Heavy Query...';

-- The Heavy Query
-- 1. Full Table Scan on Orders (LIKE '%text%')
-- 2. Hash Match/Nested Loop Join (No FK Index)
-- 3. Inefficient Data Retrieval (SELECT specific vs *)
-- 4. Sorting (ORDER BY Non-Indexed Column)

SELECT 
    *
FROM 
    Orders o
JOIN 
    Customers c ON o.CustomerID = c.CustomerID
WHERE 
    o.Details LIKE '%urgent%'   -- Force scan
    OR o.Details LIKE '%priortiy%' -- Make it worse
ORDER BY 
    c.JoinDate DESC;            -- Force sort

PRINT 'Query Execution Completed.';

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
