# 03 — Basic Aggregate Functions

Aggregate functions compute a single result from a set of rows. They are always paired with GROUP BY when you want per-group results.

---

## The Five Core Aggregates

| Function | What it does | NULL behavior |
|----------|-------------|---------------|
| `COUNT(*)` | Count all rows including NULLs | Counts NULLs |
| `COUNT(col)` | Count non-NULL values in col | Ignores NULLs |
| `COUNT(DISTINCT col)` | Count unique non-NULL values | Ignores NULLs |
| `SUM(col)` | Total of all values | Ignores NULLs |
| `AVG(col)` | Average of all values | Ignores NULLs |
| `MAX(col)` | Largest value | Ignores NULLs |
| `MIN(col)` | Smallest value | Ignores NULLs |

---

## GROUP BY

Splits rows into groups, then applies the aggregate to each group.

```sql
SELECT department, COUNT(*), AVG(salary)
FROM   employees
GROUP BY department;
```

**Rule:** Every column in SELECT that is NOT an aggregate must appear in GROUP BY.

---

## HAVING

Filters GROUPS (not rows). Applied AFTER GROUP BY.

```sql
SELECT department, COUNT(*) AS cnt
FROM   employees
GROUP BY department
HAVING COUNT(*) > 5;    -- only departments with more than 5 employees
```

**WHERE vs HAVING:**
- `WHERE` filters individual rows BEFORE grouping
- `HAVING` filters groups AFTER aggregation

```sql
-- Wrong: can't use aggregate in WHERE
WHERE COUNT(*) > 5      -- ERROR

-- Correct:
HAVING COUNT(*) > 5     -- fine
```

---

## ROUND

```sql
ROUND(value, decimal_places)

ROUND(3.14159, 2)   -- 3.14
ROUND(3.14159, 0)   -- 3
```

In PostgreSQL, ROUND requires a NUMERIC type for the second argument form:
```sql
ROUND(AVG(col)::NUMERIC, 2)   -- cast needed for ROUND with decimals
```

---

## Execution Order (Critical)

```
1. FROM / JOIN    ← assemble rows
2. WHERE          ← filter individual rows
3. GROUP BY       ← group the remaining rows
4. HAVING         ← filter groups
5. SELECT         ← compute output columns
6. DISTINCT       ← remove duplicate output rows
7. ORDER BY       ← sort
8. LIMIT / OFFSET ← cut result
```

This order explains why you can't use a SELECT alias in a WHERE or HAVING clause in some databases (PostgreSQL included for HAVING — though ORDER BY can use aliases).

---

## Conditional Aggregation

Use CASE WHEN inside an aggregate to count/sum only rows matching a condition:

```sql
-- Count rows where status = 'approved'
COUNT(CASE WHEN status = 'approved' THEN 1 END)

-- Sum only positive values
SUM(CASE WHEN amount > 0 THEN amount ELSE 0 END)

-- Proportion of 'approved' among all rows
AVG(CASE WHEN status = 'approved' THEN 1.0 ELSE 0.0 END)

-- Equivalent using FILTER (PostgreSQL syntax)
COUNT(*) FILTER (WHERE status = 'approved')
AVG(value) FILTER (WHERE category = 'X')
```

---

## Weighted Average

Standard AVG treats each row equally. A weighted average weights by another column:

```sql
-- Price weighted by units sold
SUM(price * units) / SUM(units)
```

This is different from `AVG(price)` which ignores how many units were sold at each price.

---

## Date Truncation / Formatting

For grouping by month/year:

```sql
-- PostgreSQL
DATE_TRUNC('month', date_col)        -- truncates to first of month
TO_CHAR(date_col, 'YYYY-MM')         -- format as string '2019-01'
EXTRACT(YEAR FROM date_col)          -- returns year as number
EXTRACT(MONTH FROM date_col)         -- returns month as number
```

---

## Problems

---

### 620 — Not Boring Movies

**Table:** Cinema(id, movie, description, rating)

**Ask:** Report movies with odd id AND description != 'boring', ordered by rating DESC.

**Approach:** Filter with WHERE using modulo, then ORDER BY.

```sql
SELECT *
FROM   Cinema
WHERE  id % 2 = 1
  AND  description != 'boring'
ORDER BY rating DESC;
```

**Key:** `id % 2 = 1` selects odd IDs. PostgreSQL uses `%` for modulo (also `MOD(id, 2) = 1` works).

---

### 1251 — Average Selling Price

**Tables:** Prices(product_id, start_date, end_date, price), UnitsSold(product_id, purchase_date, units)

**Ask:** Find the average selling price per product. Average = total_revenue / total_units.

**Approach:** JOIN where the purchase_date falls within the price's date range. Then compute weighted average.

```sql
SELECT p.product_id,
       COALESCE(
           ROUND(SUM(p.price * u.units)::NUMERIC / SUM(u.units), 2),
           0
       ) AS average_price
FROM   Prices p
LEFT JOIN UnitsSold u
    ON  p.product_id  = u.product_id
    AND u.purchase_date BETWEEN p.start_date AND p.end_date
GROUP BY p.product_id;
```

**Key:** 
- `BETWEEN` for date range check
- `SUM(price * units) / SUM(units)` = weighted average (NOT `AVG(price)`)
- `COALESCE(..., 0)` handles products with no sales

---

### 1075 — Project Employees I

**Tables:** Project(project_id, employee_id), Employee(employee_id, name, experience_years)

**Ask:** For each project, report average experience_years of employees (round to 2 decimal places).

```sql
SELECT p.project_id,
       ROUND(AVG(e.experience_years)::NUMERIC, 2) AS average_years
FROM   Project p
JOIN   Employee e ON p.employee_id = e.employee_id
GROUP BY p.project_id;
```

---

### 1633 — Percentage of Users Attended a Contest

**Tables:** Users(user_id, user_name), Register(contest_id, user_id)

**Ask:** For each contest, percentage of users registered = registered_users / total_users * 100. Round to 2 decimal places, order by percentage DESC, then contest_id ASC.

```sql
SELECT r.contest_id,
       ROUND(
           COUNT(r.user_id) * 100.0 / (SELECT COUNT(*) FROM Users),
           2
       ) AS percentage
FROM   Register r
GROUP BY r.contest_id
ORDER BY percentage DESC, contest_id ASC;
```

**Key:** Multiply by `100.0` (not 100) to force float division. The subquery `(SELECT COUNT(*) FROM Users)` is a scalar subquery returning total users.

---

### 1211 — Queries Quality and Percentage

**Table:** Queries(query_name, result, position, rating)

**Ask:** 
- quality = AVG(rating / position)
- poor_query_percentage = percentage of queries with rating < 3

```sql
SELECT query_name,
       ROUND(AVG(rating::NUMERIC / position), 2)  AS quality,
       ROUND(
           AVG(CASE WHEN rating < 3 THEN 1.0 ELSE 0.0 END) * 100,
           2
       ) AS poor_query_percentage
FROM   Queries
WHERE  query_name IS NOT NULL
GROUP BY query_name;
```

**Key:** Compute both metrics in one GROUP BY pass using conditional aggregation for the percentage.

---

### 1193 — Monthly Transactions I

**Table:** Transactions(id, country, state ['approved','declined'], amount, trans_date)

**Ask:** For each (month, country), report: transaction count, approved count, total amount, approved amount.

```sql
SELECT TO_CHAR(trans_date, 'YYYY-MM')        AS month,
       country,
       COUNT(*)                               AS trans_count,
       COUNT(*) FILTER (WHERE state = 'approved') AS approved_count,
       SUM(amount)                            AS trans_total_amount,
       COALESCE(SUM(amount) FILTER (WHERE state = 'approved'), 0) AS approved_total_amount
FROM   Transactions
GROUP BY TO_CHAR(trans_date, 'YYYY-MM'), country;
```

**Alternative for approved_count:**
```sql
SUM(CASE WHEN state = 'approved' THEN 1 ELSE 0 END) AS approved_count
```

---

### 1174 — Immediate Food Delivery II

**Table:** Delivery(delivery_id, customer_id, order_date, customer_pref_delivery_date)

A delivery is "immediate" if order_date = customer_pref_delivery_date.  
The "first order" per customer is the one with the minimum order_date.

**Ask:** Percentage of immediate first orders among all customers (round to 2 decimal places).

```sql
WITH first_orders AS (
    SELECT customer_id,
           MIN(order_date) AS first_order_date
    FROM   Delivery
    GROUP BY customer_id
)
SELECT ROUND(
    AVG(CASE
        WHEN d.order_date = d.customer_pref_delivery_date THEN 1.0
        ELSE 0.0
    END) * 100,
    2
) AS immediate_percentage
FROM   Delivery d
JOIN   first_orders f
    ON  d.customer_id  = f.customer_id
    AND d.order_date   = f.first_order_date;
```

**Key:** Use a CTE to find the first order per customer, then join back to check if that first order was immediate.

---

### 550 — Game Play Analysis IV

**Table:** Activity(player_id, device_id, event_date, games_played)

**Ask:** Fraction of players who logged in again the day AFTER their first login. Round to 2 decimal places.

```sql
WITH first_login AS (
    SELECT player_id, MIN(event_date) AS first_date
    FROM   Activity
    GROUP BY player_id
)
SELECT ROUND(
    COUNT(DISTINCT a.player_id)::NUMERIC / (SELECT COUNT(DISTINCT player_id) FROM Activity),
    2
) AS fraction
FROM   Activity a
JOIN   first_login f
    ON  a.player_id  = f.player_id
    AND a.event_date = f.first_date + INTERVAL '1 day';
```

**Key:** Find first login per player, then check if a login exists exactly one day later.

---

## Exam Quick Reference

| Need | Pattern |
|------|---------|
| Count all rows | `COUNT(*)` |
| Count non-null values | `COUNT(col)` |
| Count unique values | `COUNT(DISTINCT col)` |
| Filter groups | `HAVING aggregate_condition` |
| Weighted average | `SUM(val * weight) / SUM(weight)` |
| Proportion (%) | `AVG(CASE WHEN cond THEN 1.0 ELSE 0.0 END) * 100` |
| Conditional count | `COUNT(*) FILTER (WHERE cond)` |
| Group by month | `TO_CHAR(date, 'YYYY-MM')` |
| First per group | `MIN(date)` then JOIN back |
| Round result | `ROUND(val::NUMERIC, 2)` |
