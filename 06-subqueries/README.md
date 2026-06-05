# 06 — Subqueries

Subqueries let you use the result of one query inside another. They are the backbone of complex SQL logic.

---

## Types of Subqueries

### 1. Scalar Subquery
Returns exactly one row and one column. Used anywhere a single value is expected.

```sql
SELECT name,
       salary - (SELECT AVG(salary) FROM employees) AS diff_from_avg
FROM   employees;
```

### 2. Row Subquery
Returns one row with multiple columns. Rarely used directly.

### 3. Table Subquery (derived table)
Returns a table used in FROM.

```sql
SELECT *
FROM (
    SELECT department, COUNT(*) AS cnt
    FROM   employees
    GROUP BY department
) dept_counts
WHERE cnt > 5;
```

### 4. Correlated Subquery
References a column from the outer query. Runs once per outer row.

```sql
SELECT e.name
FROM   employees e
WHERE  e.salary > (
    SELECT AVG(salary)
    FROM   employees
    WHERE  department = e.department   -- references outer row
);
```

---

## CTE — Common Table Expression

A named, reusable subquery defined with `WITH`. Improves readability.

```sql
WITH high_earners AS (
    SELECT department, AVG(salary) AS avg_sal
    FROM   employees
    GROUP BY department
    HAVING AVG(salary) > 100000
)
SELECT e.name
FROM   employees e
JOIN   high_earners h ON e.department = h.department;
```

Multiple CTEs:
```sql
WITH
cte1 AS (SELECT ...),
cte2 AS (SELECT ... FROM cte1)
SELECT * FROM cte2;
```

---

## IN vs EXISTS

Both check for membership. EXISTS is often faster for large tables.

```sql
-- IN: list of values
WHERE id IN (SELECT id FROM other_table WHERE condition)

-- NOT IN: trap! If subquery returns ANY NULL, entire result is empty
WHERE id NOT IN (SELECT id FROM other WHERE condition)
-- Safe version:
WHERE id NOT IN (SELECT id FROM other WHERE id IS NOT NULL AND condition)

-- EXISTS: just checks if any row matches
WHERE EXISTS (SELECT 1 FROM other WHERE other.id = t.id)

-- NOT EXISTS: safe with NULLs
WHERE NOT EXISTS (SELECT 1 FROM other WHERE other.id = t.id)
```

---

## NOT IN NULL Trap

```sql
-- If subquery returns: (1, 2, NULL)
WHERE id NOT IN (1, 2, NULL)
-- This is equivalent to: id != 1 AND id != 2 AND id != NULL
-- id != NULL is UNKNOWN → entire condition is UNKNOWN → no rows returned!

-- Fix: filter NULLs in subquery
WHERE id NOT IN (SELECT manager_id FROM employees WHERE manager_id IS NOT NULL)
```

---

## Window Functions for Ranking

```sql
DENSE_RANK() OVER (PARTITION BY dept ORDER BY salary DESC)
```

To find top-N per group:
```sql
SELECT *
FROM (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY dept ORDER BY salary DESC) AS rnk
    FROM   employees
) ranked
WHERE rnk <= 3;
```

---

## Rolling Window

```sql
-- 7-day rolling average
AVG(amount) OVER (
    ORDER BY visit_date
    ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
)
```

---

## UNION vs UNION ALL

```sql
UNION     -- combines results, removes duplicates (slower)
UNION ALL -- combines results, keeps duplicates (faster)
```

Use UNION ALL when you know results won't overlap (e.g., two different categories).

---

## Problems

---

### 1978 — Employees Whose Manager Left the Company

**Table:** Employees(employee_id, name, manager_id, salary)

**Ask:** Find employees with salary < 30000 whose manager has left the company (manager_id not in employee_id list, but manager_id is not NULL).

```sql
SELECT employee_id
FROM   Employees
WHERE  salary < 30000
  AND  manager_id IS NOT NULL
  AND  manager_id NOT IN (
      SELECT employee_id
      FROM   Employees
  )
ORDER BY employee_id;
```

**Key:** `NOT IN` subquery finds manager_ids that don't exist as employees. Must also check `manager_id IS NOT NULL` to avoid the NOT IN null trap.

---

### 626 — Exchange Seats

**Table:** Seat(id, student)

**Ask:** Swap seats for consecutive pairs of students. If there's an odd number of seats, the last seat stays the same.

```sql
SELECT
    CASE
        WHEN id % 2 = 1 AND id + 1 <= (SELECT COUNT(*) FROM Seat) THEN id + 1
        WHEN id % 2 = 0 THEN id - 1
        ELSE id
    END AS id,
    student
FROM Seat
ORDER BY id;
```

**Key:**
- Odd id (not last): swap to id + 1
- Even id: swap to id - 1
- Last odd seat: keep same id

**Alternative using LEAD/LAG:**
```sql
SELECT
    id,
    CASE
        WHEN id % 2 = 1 THEN COALESCE(LEAD(student) OVER (ORDER BY id), student)
        ELSE LAG(student) OVER (ORDER BY id)
    END AS student
FROM Seat
ORDER BY id;
```

---

### 1341 — Movie Rating

**Tables:** Movies(movie_id, title), Users(user_id, name), MovieRating(movie_id, user_id, rating, created_at)

**Ask:**
1. Find the user who rated the most movies (if tie, alphabetically first name).
2. Find the movie with the highest average rating in February 2020 (if tie, alphabetically first title).

Return these as two rows with a single column `results`.

```sql
(
    SELECT u.name AS results
    FROM   MovieRating mr
    JOIN   Users u ON mr.user_id = u.user_id
    GROUP BY u.name
    ORDER BY COUNT(*) DESC, u.name ASC
    LIMIT 1
)
UNION ALL
(
    SELECT m.title AS results
    FROM   MovieRating mr
    JOIN   Movies m ON mr.movie_id = m.movie_id
    WHERE  DATE_TRUNC('month', mr.created_at) = '2020-02-01'
    GROUP BY m.title
    ORDER BY AVG(mr.rating) DESC, m.title ASC
    LIMIT 1
);
```

**Key:** UNION ALL combines two independent queries. Each has its own ORDER BY + LIMIT.

---

### 1321 — Restaurant Growth

**Table:** Customer(customer_id, name, visited_on, amount)

**Ask:** For each day from the 7th day onwards, compute the 7-day rolling sum and average of amounts. Round average to 2 decimal places.

```sql
WITH daily AS (
    SELECT visited_on,
           SUM(amount) AS daily_amount
    FROM   Customer
    GROUP BY visited_on
),
rolling AS (
    SELECT visited_on,
           SUM(daily_amount) OVER (
               ORDER BY visited_on
               ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
           ) AS amount,
           ROUND(AVG(daily_amount) OVER (
               ORDER BY visited_on
               ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
           )::NUMERIC, 2) AS average_amount,
           ROW_NUMBER() OVER (ORDER BY visited_on) AS rn
    FROM   daily
)
SELECT visited_on, amount, average_amount
FROM   rolling
WHERE  rn >= 7;
```

**Key:**
1. First aggregate to get daily totals (multiple entries per day)
2. Use `ROWS BETWEEN 6 PRECEDING AND CURRENT ROW` for 7-day window
3. Skip first 6 days (they don't have a full 7-day window) using ROW_NUMBER >= 7

---

### 602 — Friend Requests II: Who Has the Most Friends

**Table:** RequestAccepted(requester_id, accepter_id, accept_date)

**Ask:** Find the person with the most friends. Each accepted request creates a friendship for BOTH people.

```sql
WITH all_friends AS (
    SELECT requester_id AS id FROM RequestAccepted
    UNION ALL
    SELECT accepter_id  AS id FROM RequestAccepted
)
SELECT id, COUNT(*) AS num
FROM   all_friends
GROUP BY id
ORDER BY num DESC
LIMIT 1;
```

**Key:** UNION ALL to combine both sides (requester adds a friend AND accepter adds a friend). Then GROUP BY + COUNT.

---

### 585 — Investments in 2016

**Table:** Insurance(pid, tiv_2015, tiv_2016, lat, lon)

**Ask:** Sum tiv_2016 for policyholders who:
1. Have the same tiv_2015 as at least one other policyholder
2. Are at a unique (lat, lon) location (no other policyholder shares that location)

```sql
SELECT ROUND(SUM(tiv_2016)::NUMERIC, 2) AS tiv_2016
FROM   Insurance
WHERE  tiv_2015 IN (
    SELECT tiv_2015
    FROM   Insurance
    GROUP BY tiv_2015
    HAVING COUNT(*) > 1
)
AND (lat, lon) IN (
    SELECT lat, lon
    FROM   Insurance
    GROUP BY lat, lon
    HAVING COUNT(*) = 1
);
```

**Key:** Two IN subqueries — one for non-unique tiv_2015, one for unique location. PostgreSQL supports `(lat, lon) IN (SELECT lat, lon ...)` row-value comparisons.

---

### 185 — Department Top Three Salaries

**Tables:** Employee(id, name, salary, departmentId), Department(id, name)

**Ask:** Find employees with one of the top 3 unique salary levels in their department.

```sql
WITH ranked AS (
    SELECT e.name        AS Employee,
           d.name        AS Department,
           e.salary,
           DENSE_RANK() OVER (PARTITION BY e.departmentId ORDER BY e.salary DESC) AS rnk
    FROM   Employee e
    JOIN   Department d ON e.departmentId = d.id
)
SELECT Department, Employee, salary
FROM   ranked
WHERE  rnk <= 3;
```

**Key:** 
- `PARTITION BY departmentId` — rank within each department separately
- `DENSE_RANK()` — ensures two people with the same salary share a rank, and we don't accidentally skip ranks
- `WHERE rnk <= 3` — keep only top 3 salary levels

---

## Exam Quick Reference

| Need | Pattern |
|------|---------|
| Named reusable subquery | `WITH cte AS (SELECT ...)` |
| Value in a list from another table | `WHERE col IN (SELECT ...)` |
| Value NOT in list (safe) | `WHERE col NOT IN (SELECT ... WHERE col IS NOT NULL)` |
| Exists/doesn't exist | `WHERE [NOT] EXISTS (SELECT 1 FROM ...)` |
| Per-group top N | `DENSE_RANK() OVER (PARTITION BY ... ORDER BY ...)` |
| Rolling N-day window | `SUM() OVER (ORDER BY date ROWS BETWEEN N-1 PRECEDING AND CURRENT ROW)` |
| Combine two separate result sets | `UNION ALL` |
| Per-entity friendship counting | `UNION ALL` both sides then `GROUP BY + COUNT` |
| Multi-column IN | `WHERE (col1, col2) IN (SELECT col1, col2 FROM ...)` |
