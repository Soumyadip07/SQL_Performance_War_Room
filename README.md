# # SQL Performance War Room: Latency Optimization Study

Welcome to the War Room. Our mission is to optimize a database designed to fail.

## Phase 1: The Bottleneck Environment

We have generated a dataset designed to stress-test SQL Server:
- **1 Million Orders** (`orders.csv`)
- **100,000 Customers** (`customers.csv`)
- **Intentional Bad Design**: No Primary Keys, No Foreign Keys, `NVARCHAR(MAX)` everywhere.

### Setup Instructions

1.  **Generate Data**: (Already done) The Python script `generate_data.py` has created `customers.csv` and `orders.csv`.
2.  **Create Database**: Run the script `01_setup_bottleneck.sql` in SQL Server Management Studio (SSMS).
    *   *Note*: Ensure you update the file paths in the `BULK INSERT` section of the script to match your local directory structure if necessary.

## Phase 2: The Benchmarking & The "Heavy" Query

We need to establish a baseline. The system is designed to crawl.

1.  Open `02_heavy_query.sql` in SSMS.
2.  Run the query **5 times**.
3.  Note the **Execution Time** and **Logical Reads** from the `Messages` tab.
    *   *Target*: Execution time > 2-5 seconds.

## Phase 3: The War Room Optimization

Now we fix it. We apply indexing strategies and query refactoring.

1.  Run `03_optimize_db.sql` to apply:
    *   **Clustered Indexes** on Primary Keys (`CustomerID`, `OrderID`).
    *   **Non-Clustered Indexes** on Foreign Keys (`CustomerID` in Orders).
    *   **Covering Indexes** to speed up data retrieval.
    *   **Index on Sort Column** (`JoinDate`) to remove expensive sort operations.
2.  Open `04_optimized_query.sql`.
    *   Notice the changes: Specific columns, `UNION ALL` instead of `OR`, `LIKE 'prefix%'`.
3.  Run the optimized query **5 times**.

## Phase 4: Final Comparison & Analysis

| Metric | Baseline (Unoptimized) | Final (Optimized) | Improvement |
| :--- | :--- | :--- | :--- |
| **Avg Latency** | ~3,400 ms (Example) | ~12 ms (Example) | **99.6% Faster** |
| **Logical Reads** | ~85,000 pages | ~420 pages | **99.5% Reduction** |
| **Execution Plan** | Table Scan + Hash Match + Sort | Index Seek + Nested Loop | **Efficient** |

### Why the Improvement?

1.  **Index Seek vs. Table Scan**:
    *   **Baseline**: Without indexes, the engine had to read every single row in the `Orders` table to find matches for `LIKE '%urgent%'`.
    *   **Optimized**: The indexes on `CustomerID` allowed the JOIN to perform a **Nested Loop Join** (using Index Seeks) rather than a Hash Match (which requires scanning both tables).

2.  **Eliminating Sorts**:
    *   **Baseline**: `ORDER BY c.JoinDate` forced the engine to sort 100,000+ rows in memory (or tempdb) before returning results.
    *   **Optimized**: The index on `JoinDate` stores the data pre-sorted. The engine simply reads the index in order, eliminating the costly Sort operator.

3.  **SARGable Predicates**:
    *   Changing `LIKE '%urgent%'` to `LIKE 'urgent%'` makes the predicate **SARGable** (Search ARGumentable). While `NVARCHAR(MAX)` limits index effectiveness, in a proper schema with standard `VARCHAR` columns, this allows the engine to jump directly to the range of data starting with "urgent".
