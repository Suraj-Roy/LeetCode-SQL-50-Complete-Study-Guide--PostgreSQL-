# 04 — Sorting and Grouping

Advanced use of GROUP BY, HAVING, ORDER BY, and DISTINCT to extract ranked or filtered aggregate results.

---

## ORDER BY

```sql
ORDER BY col1 ASC, col2 DESC

-- Multiple columns: sort by col1 first, then col2 as a tiebreaker
ORDER BY salary DESC, name ASC

-- Can use column position (1-indexed)
ORDER BY 1 DESC, 2 ASC

-- Can use SELECT alias in PostgreSQL ORDER BY
SELECT name, COUNT(*) AS cnt
FROM t GROUP BY name
ORDER BY cnt DESC;    -- alias works here
```

---

## GROUP BY — Rules

```sql
SELECT department, COUNT(*), AVG(salary)
FROM   employees
GROUP BY department;
```

**The Golden Rule:** Every non-aggregate column in SELECT must be in GROUP BY.

```sql
-- Wrong: name is not in GROUP BY and not an aggregate
SELECT department, name, COUNT(*)
FROM   employees
GROUP BY department;    -- ERROR in PostgreSQL

-- Fix: add name to GROUP BY
GROUP BY department, name
```

---

## HAVING vs WHERE

| Clause | When it runs | What it filters |
|--------|-------------|-----------------|
| `WHERE` | Before GROUP BY | Individual rows |
| `HAVING` | After GROUP BY | Entire groups |

```sql
-- Count employees per dept, only show depts with > 5 people
-- and only count employees with salary > 50000
SELECT department, COUNT(*) AS cnt
FROM   employees
WHERE  salary > 50000         -- filter rows first
GROUP BY department
HAVING COUNT(*) > 5;          -- then filter groups
```

---

## COUNT(DISTINCT col)

Counts unique non-NULL values:

```sql
SELECT teacher_id, COUNT(DISTINCT subject_id) AS cnt
FROM   Teacher
GROUP BY teacher_id;
```

This answers "how many different subjects does each teacher teach?"

---

## Finding the "First" or "Only" per Group

**Minimum value in a group:**
```sql
SELECT product_id, MIN(year) AS first_year
FROM   Sales
GROUP BY product_id;
```

**Then get the full row for that minimum:**
```sql
SELECT s.product_id, s.year, s.price, s.quantity
FROM   Sales s
JOIN (
    SELECT product_id, MIN(year) AS min_year
    FROM   Sales
    GROUP BY product_id
) sub ON s.product_id = sub.product_id
     AND s.year       = sub.min_year;
```

---

## LIMIT

```sql
LIMIT n           -- return at most n rows
LIMIT n OFFSET m  -- skip m rows, then return n
```

---

## Problems

---

### 2356 — Number of Unique Subjects Taught by Each Teacher

**Table:** Teacher(teacher_id, subject_id, dept_id)

**Ask:** For each teacher, count the number of unique subjects they teach.

```sql
SELECT teacher_id,
       COUNT(DISTINCT subject_id) AS cnt
FROM   Teacher
GROUP BY teacher_id;
```

**Key:** A teacher might teach the same subject in multiple departments — DISTINCT deduplicates.

---

### 1141 — User Activity for the Past 30 Days I

**Table:** Activity(user_id, session_id, activity_date, activity_type)

**Ask:** Count distinct active users per day for the 30-day window ending on 2019-07-27 (inclusive). Only include days with at least one active user.

```sql
SELECT activity_date           AS day,
       COUNT(DISTINCT user_id) AS active_users
FROM   Activity
WHERE  activity_date > '2019-06-27'
  AND  activity_date <= '2019-07-27'
GROUP BY activity_date
HAVING COUNT(DISTINCT user_id) > 0;
```

**Key:** The date range is: `activity_date > (2019-07-27 - 30 days)` AND `<= 2019-07-27`. The HAVING clause is technically redundant here (any day in the result has ≥ 1 user) but shows the pattern.

---

### 1070 — Product Sales Analysis III

**Tables:** Sales(sale_id, product_id, year, quantity, price), Product(product_id, product_name)

**Ask:** For each product, return the first year it was sold along with quantity and price for that year.

**Approach:** Find min year per product, then join back to get the full row.

```sql
SELECT s.product_id, s.year AS first_year, s.quantity, s.price
FROM   Sales s
JOIN (
    SELECT product_id, MIN(year) AS min_year
    FROM   Sales
    GROUP BY product_id
) sub ON s.product_id = sub.product_id
     AND s.year       = sub.min_year;
```

**Note:** If a product has two rows for its first year with different quantities/prices, both rows are returned. This is correct per the problem.

---

### 596 — Classes More Than 5 Students

**Table:** Courses(student, class)

**Ask:** Find classes with at least 5 students enrolled.

```sql
SELECT class
FROM   Courses
GROUP BY class
HAVING COUNT(student) >= 5;
```

**Key:** `COUNT(student)` counts non-NULL students. Each (student, class) pair is a unique row.

---

### 1729 — Find Followers Count

**Table:** Followers(user_id, follower_id)

**Ask:** For each user, count the number of followers. Order by user_id ASC.

```sql
SELECT user_id,
       COUNT(follower_id) AS followers_count
FROM   Followers
GROUP BY user_id
ORDER BY user_id ASC;
```

---

### 619 — Biggest Single Number

**Table:** MyNumbers(num)

**Ask:** Find the largest number that appears exactly once. If no such number, return NULL.

**Approach:** GROUP BY num, HAVING COUNT = 1 to find single-occurrence numbers, then MAX.

```sql
SELECT MAX(num) AS num
FROM (
    SELECT num
    FROM   MyNumbers
    GROUP BY num
    HAVING COUNT(num) = 1
) singles;
```

**Key:** Wrapping in a subquery and then taking MAX handles the case where no single-occurrence number exists — MAX of an empty set returns NULL automatically.

---

## Exam Quick Reference

| Need | Pattern |
|------|---------|
| Sort by column | `ORDER BY col DESC` |
| Sort by multiple | `ORDER BY col1 DESC, col2 ASC` |
| Unique count | `COUNT(DISTINCT col)` |
| Filter groups | `HAVING COUNT(*) >= n` |
| First per group | `MIN(col)` + re-join |
| Top N per group | Window function `RANK()` (see topic 05) |
| Days in a window | `WHERE date > cutoff AND date <= end_date` |
| Max of filtered set | `MAX(col)` on subquery |
