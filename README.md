# LeetCode SQL 50 — Complete Study Guide (PostgreSQL)

> Goal: Understand every SQL concept deeply enough to handle any exam or interview question without getting trapped in syntax details.

---

## How to Use This Guide

Each topic folder has:
- `README.md` — concept explanation with syntax, examples, and mental models
- `solutions.sql` — every problem solved with approach notes

**Study order:** Go topic by topic. Read the concept README first, then work through solutions.

---

## Topic Map

| # | Topic | Problems | Key Concepts |
|---|-------|----------|--------------|
| 01 | [SELECT](./01-select/README.md) | 5 | WHERE, DISTINCT, NULL handling, operators |
| 02 | [Basic Joins](./02-basic-joins/README.md) | 9 | INNER/LEFT/RIGHT/FULL JOIN, self-join |
| 03 | [Aggregate Functions](./03-aggregate-functions/README.md) | 8 | COUNT, SUM, AVG, GROUP BY, HAVING |
| 04 | [Sorting & Grouping](./04-sorting-grouping/README.md) | 6 | ORDER BY, GROUP BY, HAVING, DISTINCT |
| 05 | [Advanced Select & Joins](./05-advanced-select-joins/README.md) | 7 | CASE WHEN, window functions, self-join patterns |
| 06 | [Subqueries](./06-subqueries/README.md) | 7 | CTE, correlated subquery, IN/EXISTS, ranking |
| 07 | [String / Regex](./07-string-regex/README.md) | 8 | String functions, REGEXP, UPDATE patterns |

---

## All 50 Problems

### Select (5)
| # | Problem | Key Trick |
|---|---------|-----------|
| 1757 | Recyclable and Low Fat Products | AND on two columns |
| 584  | Find Customer Referee | NULL-safe inequality |
| 595  | Big Countries | OR condition |
| 1148 | Article Views I | DISTINCT, self-reference |
| 1683 | Invalid Tweets | LENGTH() > threshold |

### Basic Joins (9)
| # | Problem | Key Trick |
|---|---------|-----------|
| 1378 | Replace Employee ID | LEFT JOIN, COALESCE |
| 1068 | Product Sales Analysis I | INNER JOIN |
| 1581 | Customer Visited No Transaction | LEFT JOIN + IS NULL |
| 197  | Rising Temperature | Self-join on date diff |
| 1661 | Average Time per Machine | Self-join aggregation |
| 577  | Employee Bonus | LEFT JOIN + NULL check |
| 1280 | Students and Examinations | CROSS JOIN + LEFT JOIN |
| 570  | Managers with 5 Direct Reports | JOIN + GROUP BY + HAVING |
| 1934 | Confirmation Rate | AVG(CASE WHEN) |

### Basic Aggregate Functions (8)
| # | Problem | Key Trick |
|---|---------|-----------|
| 620  | Not Boring Movies | MOD(), ORDER BY |
| 1251 | Average Selling Price | Weighted average |
| 1075 | Project Employees I | AVG with JOIN |
| 1633 | Percentage of Users in Contest | COUNT / total * 100 |
| 1211 | Queries Quality and Percentage | AVG of computed column |
| 1193 | Monthly Transactions I | DATE truncation + CASE |
| 1174 | Immediate Food Delivery II | First order per customer |
| 550  | Game Play Analysis IV | First login per player |

### Sorting and Grouping (6)
| # | Problem | Key Trick |
|---|---------|-----------|
| 2356 | Unique Subjects per Teacher | COUNT(DISTINCT) |
| 1141 | User Activity Past 30 Days | Date range filter |
| 1070 | Product Sales Analysis III | First year per product |
| 596  | Classes More Than 5 Students | HAVING COUNT >= 5 |
| 1729 | Find Followers Count | GROUP BY + ORDER BY |
| 619  | Biggest Single Number | MAX with HAVING COUNT=1 |

### Advanced Select and Joins (7)
| # | Problem | Key Trick |
|---|---------|-----------|
| 1731 | Employees Reporting to Manager | Self-join + ROUND |
| 1789 | Primary Department for Employee | CASE or filter |
| 610  | Triangle Judgement | CASE WHEN triangle inequality |
| 180  | Consecutive Numbers | LAG/LEAD or self-join x3 |
| 1164 | Product Price at Given Date | Subquery + date logic |
| 1204 | Last Person to Fit in Bus | Running sum ≤ weight limit |
| 1907 | Count Salary Categories | CASE + UNION ALL |

### Subqueries (7)
| # | Problem | Key Trick |
|---|---------|-----------|
| 1978 | Employees Whose Manager Left | NOT IN subquery |
| 626  | Exchange Seats | CASE WHEN on id parity |
| 1341 | Movie Rating | Two queries + UNION ALL |
| 1321 | Restaurant Growth | Rolling 7-day window |
| 602  | Friend Requests Who Has Most | UNION ALL + GROUP BY |
| 585  | Investments in 2016 | Multi-condition subquery |
| 185  | Department Top 3 Salaries | DENSE_RANK window |

### Advanced String / Regex (8)
| # | Problem | Key Trick |
|---|---------|-----------|
| 1667 | Fix Names | INITCAP or UPPER+LOWER |
| 1527 | Patients With Condition | LIKE pattern on DIAB1 |
| 196  | Delete Duplicate Emails | DELETE with self-join |
| 176  | Second Highest Salary | OFFSET or subquery |
| 1484 | Group Sold Products by Date | STRING_AGG |
| 627  | Swap Salary | UPDATE with CASE |
| 1327 | Products Ordered in Period | JOIN + date filter |
| 1517 | Valid E-Mails | REGEXP_LIKE / ~ operator |

---

## Quick Syntax Cheat Sheet (PostgreSQL)

```sql
-- NULL-safe comparison
WHERE col IS NULL
WHERE col IS NOT NULL
WHERE col != 2 OR col IS NULL   -- "not 2 and also allow nulls"

-- String length
LENGTH('hello')        -- 5

-- Modulo
5 % 2 = 1              -- PostgreSQL uses %
MOD(5, 2) = 1          -- also works

-- Date difference
date1 - date2          -- returns integer (days) in PostgreSQL
AGE(date1, date2)      -- returns interval

-- String aggregation
STRING_AGG(col, ',' ORDER BY col)

-- Conditional aggregation
SUM(CASE WHEN condition THEN 1 ELSE 0 END)
AVG(CASE WHEN condition THEN 1.0 ELSE 0.0 END)

-- Ranking
ROW_NUMBER() OVER (PARTITION BY x ORDER BY y)
RANK()       OVER (PARTITION BY x ORDER BY y)
DENSE_RANK() OVER (PARTITION BY x ORDER BY y)

-- Running total
SUM(col) OVER (ORDER BY id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)

-- Regex match (PostgreSQL)
col ~ '^[a-zA-Z]'       -- case-sensitive match
col ~* '^[a-zA-Z]'      -- case-insensitive match
col !~ 'pattern'        -- does NOT match

-- Capitalize first letter
INITCAP('hello world')  -- 'Hello World'

-- Substring
SUBSTRING(name, 1, 1)   -- first character
SUBSTRING(name, 2)      -- from position 2 onwards
LEFT(name, 1)           -- first character
```

---

## Mental Models That Unlock Everything

1. **Filtering NULLs** — `col != 2` silently drops NULL rows. Always ask: "do I want NULLs included?"
2. **LEFT JOIN + IS NULL** — the most common pattern to find "things that DON'T exist in table B"
3. **Aggregation order**: `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `ORDER BY` → `LIMIT`
4. **Window functions don't collapse rows** — they add a computed column alongside every row
5. **DENSE_RANK vs RANK** — DENSE_RANK has no gaps (1,2,2,3); RANK has gaps (1,2,2,4)
6. **Correlated subquery** — the inner query references the outer query's row; runs once per outer row
7. **CTE (WITH clause)** — just a named subquery; makes complex queries readable, not faster by itself
