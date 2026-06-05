# 05 — Advanced SELECT and Joins

This topic covers CASE WHEN expressions, window functions, and advanced join patterns like detecting consecutive values and running totals.

---

## CASE WHEN

The SQL equivalent of if-else. Returns different values based on conditions.

### Searched CASE (most common)
```sql
CASE
    WHEN condition1 THEN result1
    WHEN condition2 THEN result2
    ELSE default_result
END
```

### Simple CASE
```sql
CASE col
    WHEN 'A' THEN 'Grade A'
    WHEN 'B' THEN 'Grade B'
    ELSE 'Other'
END
```

**Use inside SELECT, WHERE, ORDER BY, aggregate functions:**
```sql
SELECT name,
       CASE
           WHEN salary > 100000 THEN 'High'
           WHEN salary > 50000  THEN 'Medium'
           ELSE 'Low'
       END AS salary_band
FROM employees;
```

---

## Window Functions

Window functions compute a result for each row using a "window" of related rows — without collapsing them (unlike GROUP BY).

### Syntax
```sql
function() OVER (
    [PARTITION BY col1, col2]   -- divide rows into groups (optional)
    [ORDER BY col3]             -- order within each partition
    [ROWS/RANGE frame]          -- which rows to include (optional)
)
```

### Key window functions

| Function | What it computes |
|----------|-----------------|
| `ROW_NUMBER()` | Unique sequential number (1,2,3,4...) |
| `RANK()` | Rank with gaps for ties (1,2,2,4) |
| `DENSE_RANK()` | Rank without gaps for ties (1,2,2,3) |
| `LAG(col, n)` | Value from n rows BEFORE current row |
| `LEAD(col, n)` | Value from n rows AFTER current row |
| `SUM(col) OVER(...)` | Running total |
| `AVG(col) OVER(...)` | Running average |
| `FIRST_VALUE(col)` | First value in the window frame |

### Examples

```sql
-- Rank employees by salary within each department
SELECT name, department, salary,
       DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS rnk
FROM employees;

-- Get previous row's value
SELECT id, date, temperature,
       LAG(temperature, 1) OVER (ORDER BY date) AS prev_temp
FROM Weather;

-- Running total of sales
SELECT date, amount,
       SUM(amount) OVER (ORDER BY date) AS running_total
FROM sales;
```

### RANK vs DENSE_RANK vs ROW_NUMBER

```
Salaries: 100, 90, 90, 80

ROW_NUMBER:  1, 2, 3, 4   (always unique)
RANK:        1, 2, 2, 4   (tied rows get same rank, next rank skips)
DENSE_RANK:  1, 2, 2, 3   (tied rows get same rank, no gap)
```

---

## Frame Clause (for running calculations)

```sql
SUM(col) OVER (
    ORDER BY date
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
)
```

Common frames:
- `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` — from start to current row
- `ROWS BETWEEN 6 PRECEDING AND CURRENT ROW` — last 7 rows (including current)
- `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING` — all rows in partition

---

## Detecting Consecutive Values

**Pattern: three-row self-join**
```sql
SELECT DISTINCT l1.num
FROM   Logs l1
JOIN   Logs l2 ON l2.id = l1.id + 1 AND l2.num = l1.num
JOIN   Logs l3 ON l3.id = l1.id + 2 AND l3.num = l1.num;
```

**Pattern: LAG/LEAD**
```sql
SELECT num
FROM (
    SELECT num,
           LAG(num, 1) OVER (ORDER BY id) AS prev,
           LEAD(num, 1) OVER (ORDER BY id) AS nxt
    FROM Logs
) t
WHERE num = prev AND num = nxt;
```

---

## Problems

---

### 1731 — The Number of Employees Which Report to Each Employee

**Table:** Employees(employee_id, name, reports_to, age)

**Ask:** For each manager, count how many employees report to them and the average age of those reports (rounded).

```sql
SELECT m.employee_id,
       m.name,
       COUNT(e.employee_id)           AS reports_count,
       ROUND(AVG(e.age))              AS average_age
FROM   Employees m
JOIN   Employees e ON e.reports_to = m.employee_id
GROUP BY m.employee_id, m.name
ORDER BY m.employee_id;
```

**Key:** Self-join where the manager's employee_id = employee's reports_to.

---

### 1789 — Primary Department for Each Employee

**Table:** Employee(employee_id, department_id, primary_flag ['Y','N'])

**Ask:** Return each employee's primary department. If an employee belongs to only one department, that's their primary (even if primary_flag = 'N').

**Approach:**
- If primary_flag = 'Y' → that's their primary
- If an employee has only one row → return that row

```sql
SELECT employee_id, department_id
FROM   Employee
WHERE  primary_flag = 'Y'

UNION

SELECT employee_id, department_id
FROM   Employee
GROUP BY employee_id, department_id
HAVING COUNT(*) = 1
   AND employee_id NOT IN (
       SELECT employee_id FROM Employee WHERE primary_flag = 'Y'
   );
```

**Cleaner alternative:**
```sql
SELECT employee_id, department_id
FROM   Employee
WHERE  primary_flag = 'Y'
   OR  employee_id IN (
       SELECT employee_id
       FROM   Employee
       GROUP BY employee_id
       HAVING COUNT(*) = 1
   );
```

---

### 610 — Triangle Judgement

**Table:** Triangle(x, y, z)

**Ask:** For each row, check if x, y, z can form a triangle.

Triangle inequality: sum of any two sides must be greater than the third.

```sql
SELECT x, y, z,
       CASE
           WHEN x + y > z AND y + z > x AND x + z > y
           THEN 'Yes'
           ELSE 'No'
       END AS triangle
FROM   Triangle;
```

---

### 180 — Consecutive Numbers

**Table:** Logs(id, num)

**Ask:** Find all numbers that appear at least three times consecutively.

**Approach 1: Three-way self-join on consecutive IDs**
```sql
SELECT DISTINCT l1.num AS ConsecutiveNums
FROM   Logs l1
JOIN   Logs l2 ON l2.id = l1.id + 1 AND l2.num = l1.num
JOIN   Logs l3 ON l3.id = l1.id + 2 AND l3.num = l1.num;
```

**Approach 2: LAG/LEAD (cleaner)**
```sql
SELECT DISTINCT num AS ConsecutiveNums
FROM (
    SELECT num,
           LAG(num, 1) OVER (ORDER BY id) AS prev1,
           LAG(num, 2) OVER (ORDER BY id) AS prev2
    FROM   Logs
) t
WHERE num = prev1 AND num = prev2;
```

**Key:** Approach 1 assumes IDs are consecutive integers. Approach 2 (LAG) is more robust.

---

### 1164 — Product Price at a Given Date

**Table:** Products(product_id, new_price, change_date)

**Ask:** Find the price of each product on 2019-08-16. A product's price is the new_price from its most recent change ON OR BEFORE 2019-08-16. If no price change before that date, price = 10 (default).

```sql
WITH latest_before AS (
    SELECT DISTINCT ON (product_id)
           product_id,
           new_price AS price
    FROM   Products
    WHERE  change_date <= '2019-08-16'
    ORDER BY product_id, change_date DESC
)
SELECT p.product_id,
       COALESCE(lb.price, 10) AS price
FROM   (SELECT DISTINCT product_id FROM Products) p
LEFT JOIN latest_before lb ON p.product_id = lb.product_id;
```

**Key:** `DISTINCT ON (product_id)` is a PostgreSQL feature that returns one row per product_id — the first row after ordering, which with `ORDER BY change_date DESC` is the most recent.

**Alternative without DISTINCT ON:**
```sql
SELECT p.product_id,
       COALESCE(sub.price, 10) AS price
FROM   (SELECT DISTINCT product_id FROM Products) p
LEFT JOIN (
    SELECT product_id, new_price AS price
    FROM   Products
    WHERE  (product_id, change_date) IN (
        SELECT product_id, MAX(change_date)
        FROM   Products
        WHERE  change_date <= '2019-08-16'
        GROUP BY product_id
    )
) sub ON p.product_id = sub.product_id;
```

---

### 1204 — Last Person to Fit in the Bus

**Table:** Queue(person_id, person_name, weight, turn)

turn is the boarding order. Bus weight limit = 1000 kg.

**Ask:** Find the name of the last person who can board without exceeding 1000 kg.

**Approach:** Compute running total of weight ordered by turn. Find the last person where running total ≤ 1000.

```sql
SELECT person_name
FROM (
    SELECT person_name,
           SUM(weight) OVER (ORDER BY turn) AS cumulative_weight
    FROM   Queue
) t
WHERE cumulative_weight <= 1000
ORDER BY cumulative_weight DESC
LIMIT 1;
```

**Key:** Running sum via `SUM(weight) OVER (ORDER BY turn)`. The person with the largest cumulative weight that still ≤ 1000 is the answer.

---

### 1907 — Count Salary Categories

**Table:** Accounts(account_id, income)

**Ask:** Count how many accounts fall into each category:
- "Low Salary": income < 20000
- "Average Salary": 20000 <= income <= 50000
- "High Salary": income > 50000

Return all three categories even if count = 0.

**Approach:** UNION ALL to guarantee all three categories appear.

```sql
SELECT 'Low Salary'     AS category,
       COUNT(*) AS accounts_count
FROM   Accounts WHERE income < 20000

UNION ALL

SELECT 'Average Salary' AS category,
       COUNT(*) AS accounts_count
FROM   Accounts WHERE 20000 <= income AND income <= 50000

UNION ALL

SELECT 'High Salary'    AS category,
       COUNT(*) AS accounts_count
FROM   Accounts WHERE income > 50000;
```

**Key:** UNION ALL (not UNION) because each SELECT returns a different category — no deduplication needed. This also guarantees the 0-count categories appear.

**Alternative with CASE + GROUP BY:**
```sql
SELECT category, COUNT(*) AS accounts_count
FROM (
    SELECT CASE
               WHEN income < 20000            THEN 'Low Salary'
               WHEN income BETWEEN 20000 AND 50000 THEN 'Average Salary'
               ELSE 'High Salary'
           END AS category
    FROM Accounts
) t
GROUP BY category;
-- NOTE: this version will NOT show categories with 0 count
```

---

## Exam Quick Reference

| Need | Pattern |
|------|---------|
| If-else in SELECT | `CASE WHEN ... THEN ... ELSE ... END` |
| Rank without gaps | `DENSE_RANK() OVER (PARTITION BY x ORDER BY y)` |
| Previous row value | `LAG(col, 1) OVER (ORDER BY id)` |
| Running total | `SUM(col) OVER (ORDER BY date)` |
| 3 consecutive rows | Self-join with `id+1`, `id+2` OR LAG ×2 |
| Latest row per group | `DISTINCT ON (col) ... ORDER BY col, date DESC` |
| Always show all categories | `UNION ALL` separate SELECT per category |
| Self-comparison in same table | Self-join with different aliases |
