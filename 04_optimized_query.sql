-- Phase 4: The Final Comparison
-- Run this query after applying the optimizations (indexes).

USE PerformanceWarRoom;
GO

SET STATISTICS TIME ON;
SET STATISTICS IO ON;

PRINT 'Starting Optimized Query...';

/* 
   Query Refactoring Explainer:
   1. Specific Columns: SELECT o.OrderID... instead of * 
      - Reduces network I/O and memory usage.
   2. Prefix Search: LIKE 'urgent%' instead of '%urgent%'
      - Allows Index Seek if column is indexed (SARGable).
   3. UNION ALL: Replaces OR condition
      - Can use separate indexes for each condition; faster than OR which might force a full scan.
      - Note: UNION ALL includes duplicates if a row matches both conditions. 
*/

SELECT 
    o.OrderID, 
    c.Name, 
    o.Details, 
    c.Email, 
    o.Total, 
    c.JoinDate
FROM 
    Orders o
    JOIN Customers c ON o.CustomerID = c.CustomerID
WHERE 
    o.Details LIKE 'urgent%'

UNION ALL

SELECT 
    o.OrderID, 
    c.Name, 
    o.Details, 
    c.Email, 
    o.Total, 
    c.JoinDate
FROM 
    Orders o
    JOIN Customers c ON o.CustomerID = c.CustomerID
WHERE 
    o.Details LIKE 'priority%'

ORDER BY 
    JoinDate DESC;

PRINT 'Query Execution Completed.';

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
