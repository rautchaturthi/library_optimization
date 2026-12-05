# Overdue Books Report Query Optimization

## 1. Objective

Refactor the library's overdue-books report query, measure its execution time before and after optimization, and document the changes.

## 2. Database and tables

Database: `library_optimization`

Tables: `books`, `members`, and `loans`.

The sample dataset contains 5 books, 5 members, and 8 loan records. The overdue report returned 4 matching records during testing.

## 3. Original overdue-books report query

```sql
SELECT
    l.loan_id,
    b.title,
    m.member_name,
    l.loan_date,
    l.due_date,
    DATEDIFF(CURDATE(), l.due_date) AS days_overdue
FROM loans l
JOIN books b ON l.book_id = b.book_id
JOIN members m ON l.member_id = m.member_id
WHERE l.due_date < CURDATE()
  AND l.return_date IS NULL
  AND l.status = 'Issued';
```

This query joins loans to books and members, selects loans whose due dates have passed, excludes returned books, and calculates the number of days overdue.

## 4. Before-optimization benchmark

The benchmark expression was run 1,000 times using `SELECT BENCHMARK(1000, (...))`.

Measured elapsed time: **0.0470 seconds** (approximately 47.0 ms).

## 5. Existing indexes

Index inspection showed:
- `books`: primary key on `book_id`
- `members`: primary key on `member_id`
- `loans`: primary key on `loan_id`
- `loans`: indexes on `book_id` and `member_id`

The join key columns were already indexed, so duplicate indexes on those columns were unnecessary.

## 6. Optimization performed

A composite index was added to the `loans` table for the report's filter conditions:

```sql
CREATE INDEX idx_loans_overdue
ON loans (status, return_date, due_date);
```

The joins were retained because the join columns already had indexes. The composite index places equality conditions (`status`, `return_date`) before the date range condition (`due_date`).

## 7. After-optimization benchmark

The same `BENCHMARK(1000, (...))` expression was run after creating the index.

Measured elapsed time: **0.0366 seconds** (approximately 36.6 ms).

## 8. Before-and-after comparison

| Measurement | Time |
|---|---:|
| Before optimization | 0.0470 seconds |
| After optimization | 0.0366 seconds |
| Difference | 0.0104 seconds |
| Relative reduction | 22.1% |

The measured time after adding the index was lower by approximately **22.1%** in this run.

## 9. Conclusion and limitations

The overdue-books report returned the expected overdue records. A composite index was added to support its filtering conditions, while existing indexes continued to support the joins.

The measured benchmark time decreased from 0.0470 seconds to 0.0366 seconds. This is an observed result from this test run, not a guarantee of the same improvement on every run.

The test database is very small (8 loan records). On small tables, MySQL may choose a table scan instead of an index, and timing can vary. For a stronger evaluation, test with a larger dataset, run multiple trials, compare averages, and inspect the query plan with `EXPLAIN` to confirm whether `idx_loans_overdue` is used.

## 10. Useful verification commands

```sql
SHOW INDEX FROM loans;

EXPLAIN
SELECT
    l.loan_id,
    b.title,
    m.member_name,
    l.loan_date,
    l.due_date,
    DATEDIFF(CURDATE(), l.due_date) AS days_overdue
FROM loans l
JOIN books b ON l.book_id = b.book_id
JOIN members m ON l.member_id = m.member_id
WHERE l.due_date < CURDATE()
  AND l.return_date IS NULL
  AND l.status = 'Issued';
```
