# 01 — SELECT

The foundation of every SQL query. You filter rows, pick columns, and handle NULL values.

---

## Core Syntax

```sql
SELECT column1, column2, ...
FROM   table_name
WHERE  condition
ORDER BY column [ASC|DESC]
LIMIT  n;
```

---

## WHERE Clause — Operators

| Operator | Meaning | Example |
|----------|---------|---------|
| `=` | Equal | `status = 'Y'` |
| `!=` or `<>` | Not equal | `id != 2` |
| `>`, `<`, `>=`, `<=` | Comparison | `age >= 18` |
| `AND` | Both must be true | `a = 1 AND b = 2` |
| `OR` | Either must be true | `a = 1 OR b = 2` |
| `NOT` | Negation | `NOT (a = 1)` |
| `IN (...)` | Match any in list | `id IN (1, 2, 3)` |
| `NOT IN (...)` | Match none in list | `id NOT IN (1, 2)` |
| `BETWEEN x AND y` | Inclusive range | `age BETWEEN 18 AND 30` |
| `LIKE` | Pattern match | `name LIKE 'A%'` |
| `IS NULL` | Column has no value | `referee_id IS NULL` |
| `IS NOT NULL` | Column has a value | `email IS NOT NULL` |

---

## DISTINCT

Removes duplicate rows from the result.

```sql
SELECT DISTINCT author_id FROM Views;
```

Use DISTINCT when the same value can appear multiple times and you only want unique ones.

---

## NULL — The Most Common Trap

NULL means "unknown" or "missing". It is NOT zero, NOT empty string.

**Critical rules:**
```sql
NULL = NULL    -- FALSE (not true!)
NULL != 2      -- FALSE (not true — NULL comparisons always yield NULL/unknown)
NULL IS NULL   -- TRUE  (correct way to check)
```

**The trap in real problems:**
```sql
-- This MISSES rows where referee_id is NULL:
WHERE referee_id != 2

-- This CORRECTLY includes rows where referee_id is NULL:
WHERE referee_id != 2 OR referee_id IS NULL
```

**Why?** SQL uses three-valued logic (TRUE / FALSE / NULL). Any comparison with NULL yields NULL, which is treated as FALSE in WHERE clauses.

---

## LIKE Patterns

```sql
'%'   -- matches any sequence of characters (including empty)
'_'   -- matches exactly one character

name LIKE 'A%'      -- starts with A
name LIKE '%son'    -- ends with son
name LIKE '%at%'    -- contains "at"
name LIKE '_at'     -- three-letter word ending in "at" (cat, bat, hat)
```

---

## LENGTH()

```sql
LENGTH('hello')     -- 5
LENGTH('')          -- 0
LENGTH(NULL)        -- NULL
```

In PostgreSQL, `LENGTH()` counts characters. Use `OCTET_LENGTH()` for bytes.

---

## Problems

---

### 1757 — Recyclable and Low Fat Products

**Table:** Products(product_id, low_fats, recyclable)  
Both columns are ENUM('Y', 'N').

**Ask:** Return product_id where low_fats = 'Y' AND recyclable = 'Y'.

**Approach:** Simple AND filter on two columns.

```sql
SELECT product_id
FROM   Products
WHERE  low_fats = 'Y'
  AND  recyclable = 'Y';
```

**Key point:** When both conditions must hold, use AND.

---

### 584 — Find Customer Referee

**Table:** Customer(id, name, referee_id)  
referee_id can be NULL.

**Ask:** Find names of customers NOT referred by customer with id = 2.

**Approach:** The NULL trap problem. `referee_id != 2` won't return rows where referee_id IS NULL because NULL != 2 evaluates to NULL (unknown), not TRUE.

```sql
SELECT name
FROM   Customer
WHERE  referee_id != 2
    OR referee_id IS NULL;
```

**Mental model:** Think "who is NOT customer 2's referral?" — that includes people with no referrer at all.

---

### 595 — Big Countries

**Table:** World(name, continent, area, population, gdp)

**Ask:** A country is big if area >= 3,000,000 OR population >= 25,000,000. Return name, population, area.

**Approach:** OR condition — either criterion qualifies the country.

```sql
SELECT name, population, area
FROM   World
WHERE  area >= 3000000
    OR population >= 25000000;
```

**Key point:** OR means at least one condition must be true.

---

### 1148 — Article Views I

**Table:** Views(article_id, author_id, viewer_id, view_date)  
When author_id = viewer_id, the author viewed their own article.

**Ask:** Find all authors who viewed at least one of their own articles. Return sorted author_id.

**Approach:** Filter where author_id = viewer_id, then DISTINCT to avoid duplicates (same author can view multiple articles).

```sql
SELECT DISTINCT author_id AS id
FROM   Views
WHERE  author_id = viewer_id
ORDER BY author_id;
```

**Key point:** DISTINCT removes the duplicates that occur when the same author appears multiple times after filtering.

---

### 1683 — Invalid Tweets

**Table:** Tweets(tweet_id, content)

**Ask:** Find tweet_ids where the content has more than 15 characters.

**Approach:** Use LENGTH() to measure string length, filter with > 15.

```sql
SELECT tweet_id
FROM   Tweets
WHERE  LENGTH(content) > 15;
```

**Key point:** LENGTH() in PostgreSQL counts characters. The condition is strictly greater than 15, not >= 15.

---

## Exam Quick Reference

| Scenario | Pattern |
|----------|---------|
| Column equals value | `WHERE col = 'val'` |
| Column not equal (nullable) | `WHERE col != val OR col IS NULL` |
| Either condition | `WHERE a OR b` |
| Both conditions | `WHERE a AND b` |
| No duplicates | `SELECT DISTINCT col` |
| String length check | `WHERE LENGTH(col) > n` |
| Pattern matching | `WHERE col LIKE 'prefix%'` |
| Value in a set | `WHERE col IN (1, 2, 3)` |
| NULL check | `WHERE col IS NULL` |
