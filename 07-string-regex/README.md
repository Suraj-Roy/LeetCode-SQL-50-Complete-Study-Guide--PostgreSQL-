# 07 — Advanced String Functions / Regex / Clause

String manipulation, pattern matching, UPDATE statements, and DELETE patterns.

---

## String Functions Reference

| Function | Description | Example |
|----------|-------------|---------|
| `LENGTH(s)` | Character count | `LENGTH('hello')` → 5 |
| `UPPER(s)` | All uppercase | `UPPER('hello')` → 'HELLO' |
| `LOWER(s)` | All lowercase | `LOWER('HELLO')` → 'hello' |
| `INITCAP(s)` | First letter of each word capitalized | `INITCAP('hello world')` → 'Hello World' |
| `LEFT(s, n)` | First n characters | `LEFT('hello', 2)` → 'he' |
| `RIGHT(s, n)` | Last n characters | `RIGHT('hello', 2)` → 'lo' |
| `SUBSTRING(s, start, len)` | Extract substring | `SUBSTRING('hello', 2, 3)` → 'ell' |
| `SUBSTRING(s, start)` | From start to end | `SUBSTRING('hello', 2)` → 'ello' |
| `CONCAT(s1, s2, ...)` | Concatenate | `CONCAT('a', 'b')` → 'ab' |
| `s1 \|\| s2` | Concatenate operator | `'a' \|\| 'b'` → 'ab' |
| `TRIM(s)` | Remove leading/trailing spaces | `TRIM(' hi ')` → 'hi' |
| `LTRIM(s)` | Remove leading spaces | |
| `RTRIM(s)` | Remove trailing spaces | |
| `REPLACE(s, from, to)` | Replace substring | `REPLACE('abc', 'b', 'x')` → 'axc' |
| `POSITION(sub IN s)` | Find position | `POSITION('l' IN 'hello')` → 3 |
| `STRPOS(s, sub)` | Find position | `STRPOS('hello', 'l')` → 3 |
| `SPLIT_PART(s, delim, n)` | Split by delimiter | `SPLIT_PART('a,b,c', ',', 2)` → 'b' |
| `STRING_AGG(col, delim ORDER BY ...)` | Aggregate strings | Joins column values with delimiter |
| `REGEXP_REPLACE(s, pat, rep)` | Regex replace | |

---

## Capitalizing First Letter Only

```sql
-- Full PostgreSQL: INITCAP does the whole string
INITCAP('alice')    -- 'Alice'
INITCAP('ALICE')    -- 'Alice' (also lowercases rest)

-- Manual: combine UPPER of first char + LOWER of the rest
UPPER(LEFT(name, 1)) || LOWER(SUBSTRING(name, 2))
-- 'alice' → 'A' || 'lice' → 'Alice'
-- 'ALICE' → 'A' || 'lice' → 'Alice'
```

---

## LIKE Patterns (reminder)

```sql
LIKE 'DIAB1%'       -- starts with 'DIAB1'
LIKE '%DIAB1%'      -- contains 'DIAB1'
LIKE '% DIAB1%'     -- 'DIAB1' as a word (space before, anything after)
```

For the patient conditions problem:
- The condition must be the first in the list: `LIKE 'DIAB1%'`
- OR not the first but preceded by a space: `LIKE '% DIAB1%'`
- Combined: `LIKE 'DIAB1%' OR conditions LIKE '% DIAB1%'`

---

## Regular Expressions in PostgreSQL

```sql
-- Match operator: ~  (case-sensitive)
col ~ 'pattern'

-- Not match: !~
col !~ 'pattern'

-- Case-insensitive: ~*
col ~* 'pattern'

-- REGEXP_LIKE function (PostgreSQL 15+)
-- Use ~ operator for broader compatibility
```

### Common regex patterns:
```
^           -- start of string
$           -- end of string
.           -- any single character
[abc]       -- any of a, b, c
[a-z]       -- any lowercase letter
[A-Za-z]    -- any letter
[0-9]       -- any digit
\d          -- any digit (in some contexts)
+           -- one or more of preceding
*           -- zero or more of preceding
{n}         -- exactly n of preceding
{n,m}       -- between n and m of preceding
[^abc]      -- NOT any of a, b, c
```

### Email validation pattern:
```sql
-- Valid email: starts with letter/digit, has @, has domain, ends with .com etc.
email ~ '^[a-zA-Z][a-zA-Z0-9_.-]*@leetcode\.com$'
```

---

## STRING_AGG

Aggregates string values into a single string with a separator.

```sql
STRING_AGG(product, ',' ORDER BY product)
-- ['apple', 'banana', 'mango'] → 'apple,banana,mango'
```

Different from `GROUP_CONCAT` (MySQL) but identical in concept.

---

## UPDATE with CASE

Update column values based on conditions:

```sql
UPDATE table
SET col = CASE
    WHEN condition1 THEN value1
    WHEN condition2 THEN value2
    ELSE col  -- keep existing value
END
WHERE ...;
```

---

## DELETE Duplicate Rows

```sql
-- Keep the row with the minimum id; delete all others
DELETE FROM Person
WHERE id NOT IN (
    SELECT MIN(id)
    FROM   Person
    GROUP BY email
);

-- Alternative using self-join
DELETE FROM Person p1
USING Person p2
WHERE p1.email = p2.email
  AND p1.id > p2.id;
```

---

## OFFSET for Nth Value

```sql
-- Second highest salary
SELECT DISTINCT salary
FROM   Employee
ORDER BY salary DESC
LIMIT 1 OFFSET 1;   -- skip the highest, take the next

-- Returns NULL if there's only one distinct salary:
-- Wrap in subquery and use COALESCE
SELECT COALESCE(
    (SELECT DISTINCT salary
     FROM   Employee
     ORDER BY salary DESC
     LIMIT 1 OFFSET 1),
    NULL
) AS SecondHighestSalary;
```

---

## Problems

---

### 1667 — Fix Names in a Table

**Table:** Users(user_id, name)  
Names have inconsistent capitalization.

**Ask:** Fix each name: first letter uppercase, rest lowercase.

```sql
SELECT user_id,
       CONCAT(UPPER(LEFT(name, 1)), LOWER(SUBSTRING(name, 2))) AS name
FROM   Users
ORDER BY user_id;
```

**PostgreSQL shortcut:**
```sql
SELECT user_id, INITCAP(LOWER(name)) AS name
FROM   Users
ORDER BY user_id;
-- LOWER first ensures INITCAP doesn't leave capitals in the middle
```

**Note:** INITCAP treats each word separately. For single-word names, it's equivalent to the CONCAT approach.

---

### 1527 — Patients With a Condition

**Table:** Patients(patient_id, patient_name, conditions)

conditions is a space-separated list of condition codes.

**Ask:** Find patients who have Type I Diabetes (condition code starts with "DIAB1").

```sql
SELECT patient_id, patient_name, conditions
FROM   Patients
WHERE  conditions LIKE 'DIAB1%'
    OR conditions LIKE '% DIAB1%';
```

**Key:** Two LIKE patterns:
- `'DIAB1%'` — DIAB1 is the first condition in the list
- `'% DIAB1%'` — DIAB1 appears after a space (i.e., not the first condition)

**Alternative with regex:**
```sql
WHERE conditions ~ '(^| )DIAB1'
-- ^ = start of string, | = OR, space = word boundary
```

---

### 196 — Delete Duplicate Emails

**Table:** Person(id, email)

**Ask:** Delete all duplicate emails, keeping only the row with the smallest id.

```sql
DELETE FROM Person
WHERE id NOT IN (
    SELECT MIN(id)
    FROM   Person
    GROUP BY email
);
```

**Alternative (PostgreSQL USING syntax):**
```sql
DELETE FROM Person p1
USING Person p2
WHERE p1.email = p2.email
  AND p1.id > p2.id;
```

**Key:** For each email, find the minimum id (that's the one to keep). Delete all other ids.

---

### 176 — Second Highest Salary

**Table:** Employee(id, salary)

**Ask:** Return the second highest distinct salary. If it doesn't exist, return NULL.

```sql
SELECT MAX(salary) AS SecondHighestSalary
FROM   Employee
WHERE  salary < (SELECT MAX(salary) FROM Employee);
```

**Key:**
- Inner subquery finds the max salary
- Outer query finds the max salary BELOW that max = second highest
- If only one distinct salary exists, the outer MAX returns NULL automatically

**Alternative with OFFSET:**
```sql
SELECT (
    SELECT DISTINCT salary
    FROM   Employee
    ORDER BY salary DESC
    LIMIT 1 OFFSET 1
) AS SecondHighestSalary;
```

Wrapping in a scalar subquery ensures NULL is returned when there's no second distinct salary.

---

### 1484 — Group Sold Products By The Date

**Table:** Activities(sell_date, product)

**Ask:** For each sell_date, count distinct products and list them alphabetically (comma-separated).

```sql
SELECT sell_date,
       COUNT(DISTINCT product)                      AS num_sold,
       STRING_AGG(DISTINCT product, ',' ORDER BY product) AS products
FROM   Activities
GROUP BY sell_date
ORDER BY sell_date;
```

**Key:** `STRING_AGG(DISTINCT product, ',' ORDER BY product)` — the DISTINCT deduplicates products, ORDER BY sorts them alphabetically.

---

### 627 — Swap Salary

**Table:** Salary(id, name, sex, salary)

**Ask:** Swap all 'm' values to 'f' and all 'f' values to 'm' in the sex column. Do it with a single UPDATE.

```sql
UPDATE Salary
SET sex = CASE
    WHEN sex = 'm' THEN 'f'
    ELSE 'm'
END;
```

**Key:** No WHERE clause needed — every row gets updated. The CASE handles both directions in one pass.

---

### 1327 — List the Products Ordered in a Period

**Tables:** Products(product_id, product_name, product_category), Orders(product_id, order_date, unit)

**Ask:** List products with at least 100 units ordered in February 2020.

```sql
SELECT p.product_name,
       SUM(o.unit) AS unit
FROM   Products p
JOIN   Orders o ON p.product_id = o.product_id
WHERE  o.order_date >= '2020-02-01'
  AND  o.order_date <  '2020-03-01'
GROUP BY p.product_name
HAVING SUM(o.unit) >= 100;
```

**Key:** Date range filter for February 2020. Use `>= '2020-02-01' AND < '2020-03-01'` instead of LIKE (dates aren't strings). HAVING filters after aggregation.

---

### 1517 — Find Users With Valid E-Mails

**Table:** Users(user_id, name, mail)

**Ask:** Find users with valid emails. Valid email:
- Prefix: starts with a letter, then letters/digits/underscore/period/dash
- Domain: exactly @leetcode.com

```sql
SELECT user_id, name, mail
FROM   Users
WHERE  mail ~ '^[a-zA-Z][a-zA-Z0-9_.\-]*@leetcode\.com$';
```

**Regex breakdown:**
- `^` — start of string
- `[a-zA-Z]` — first char must be a letter
- `[a-zA-Z0-9_.\-]*` — zero or more letters, digits, underscore, dot, or dash
- `@leetcode\.com` — literal @leetcode.com (dot escaped with `\.`)
- `$` — end of string

---

## Exam Quick Reference

| Need | Pattern |
|------|---------|
| First letter upper, rest lower | `UPPER(LEFT(name,1)) \|\| LOWER(SUBSTRING(name,2))` |
| Capitalize (PostgreSQL) | `INITCAP(LOWER(name))` |
| Contains substring | `LIKE '%substr%'` |
| Starts with substring | `LIKE 'substr%'` |
| Word boundary match | `~ '(^| )WORD'` |
| Aggregate strings | `STRING_AGG(col, ',' ORDER BY col)` |
| Distinct aggregated strings | `STRING_AGG(DISTINCT col, ',' ORDER BY col)` |
| Swap two values | `UPDATE SET col = CASE WHEN col = 'a' THEN 'b' ELSE 'a' END` |
| Delete duplicates (keep min id) | `DELETE WHERE id NOT IN (SELECT MIN(id) FROM t GROUP BY email)` |
| Nth highest value | `SELECT MAX(col) WHERE col < (SELECT MAX(col) FROM t)` |
| Regex match | `col ~ 'pattern'` |
| Email validation | `mail ~ '^[a-zA-Z][a-zA-Z0-9_.\-]*@domain\.com$'` |
