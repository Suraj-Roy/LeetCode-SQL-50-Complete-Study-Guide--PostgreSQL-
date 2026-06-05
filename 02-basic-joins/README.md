# 02 — Basic Joins

Joins combine rows from two or more tables based on a related column. Master the four join types and you can handle almost any multi-table query.

---

## The Four Join Types

```
Table A       Table B
  1             1
  2             2
  3             4
```

### INNER JOIN
Returns only rows that have a match in BOTH tables.
```sql
SELECT * FROM A INNER JOIN B ON A.id = B.id;
-- Returns: 1, 2
```

### LEFT JOIN (LEFT OUTER JOIN)
Returns ALL rows from the LEFT table, and matched rows from the right.
If no match in right table → columns from right table are NULL.
```sql
SELECT * FROM A LEFT JOIN B ON A.id = B.id;
-- Returns: 1 (matched), 2 (matched), 3 (right side NULL)
```

### RIGHT JOIN (RIGHT OUTER JOIN)
Returns ALL rows from the RIGHT table, matched rows from left.
```sql
SELECT * FROM A RIGHT JOIN B ON A.id = B.id;
-- Returns: 1 (matched), 2 (matched), 4 (left side NULL)
```

### FULL OUTER JOIN
Returns ALL rows from BOTH tables, NULLs filled in where no match.
```sql
SELECT * FROM A FULL OUTER JOIN B ON A.id = B.id;
-- Returns: 1, 2, 3 (right NULL), 4 (left NULL)
```

---

## Venn Diagram Mental Model

```
LEFT JOIN:              INNER JOIN:         LEFT JOIN + IS NULL:
  ████████▓▓▓             ▓▓▓▓▓               ████████
  All of A  +             Only               Only A with
  matching B              overlap            no match in B
```

---

## The "Anti-Join" Pattern

Find rows in table A that have NO match in table B:

```sql
SELECT a.*
FROM   a
LEFT JOIN b ON a.id = b.a_id
WHERE  b.a_id IS NULL;   -- the join failed → no match exists
```

This is the single most tested JOIN pattern on LeetCode.

---

## Self Join

A table joined to itself. Useful for comparing rows within the same table.

```sql
SELECT a.id, b.id
FROM   employees a
JOIN   employees b ON a.manager_id = b.id;
```

Use different aliases (a, b) to distinguish the two "copies".

---

## CROSS JOIN

Every row from A matched with every row from B (cartesian product).
```sql
SELECT * FROM students CROSS JOIN subjects;
-- If students has 3 rows and subjects has 2, result has 6 rows
```

---

## COALESCE

Returns the first non-NULL value from its arguments.

```sql
COALESCE(unique_id, 'N/A')  -- use 'N/A' if unique_id is NULL
COALESCE(a, b, c)           -- returns first non-null among a, b, c
```

---

## Problems

---

### 1378 — Replace Employee ID With The Unique Identifier

**Tables:** Employees(id, name), EmployeeUNI(id, unique_id)  
Not every employee has a unique_id entry.

**Ask:** Show unique_id and name for all employees. If no unique_id, show NULL.

**Approach:** LEFT JOIN — keep all employees, bring in unique_id where it exists.

```sql
SELECT eu.unique_id, e.name
FROM   Employees e
LEFT JOIN EmployeeUNI eu ON e.id = eu.id;
```

**Key:** INNER JOIN would drop employees without a unique_id. LEFT JOIN keeps them with NULL.

---

### 1068 — Product Sales Analysis I

**Tables:** Sales(sale_id, product_id, year, quantity, price), Product(product_id, product_name)

**Ask:** Report product_name, year, price for every sale.

**Approach:** INNER JOIN — every sale must have a matching product.

```sql
SELECT p.product_name, s.year, s.price
FROM   Sales s
JOIN   Product p ON s.product_id = p.product_id;
```

---

### 1581 — Customer Who Visited but Did Not Make Any Transactions

**Tables:** Visits(visit_id, customer_id), Transactions(transaction_id, visit_id, amount)

**Ask:** Find customer_id and how many times they visited without making any transactions.

**Approach:** LEFT JOIN Visits → Transactions. Where transaction_id IS NULL, the visit had no transaction.

```sql
SELECT v.customer_id, COUNT(*) AS count_no_trans
FROM   Visits v
LEFT JOIN Transactions t ON v.visit_id = t.visit_id
WHERE  t.transaction_id IS NULL
GROUP BY v.customer_id;
```

**Pattern:** LEFT JOIN + IS NULL = anti-join (find what's missing).

---

### 197 — Rising Temperature

**Table:** Weather(id, recordDate, temperature)

**Ask:** Find all ids where temperature is higher than the previous day.

**Approach:** Self-join the table where today's date = yesterday's date + 1 day.

```sql
SELECT w1.id
FROM   Weather w1
JOIN   Weather w2
    ON w1.recordDate = w2.recordDate + INTERVAL '1 day'
WHERE  w1.temperature > w2.temperature;
```

**Key:** In PostgreSQL, add days with `+ INTERVAL '1 day'` or `+ 1` (for DATE type).

**Alternative using LAG:**
```sql
SELECT id
FROM (
    SELECT id,
           temperature,
           LAG(temperature) OVER (ORDER BY recordDate) AS prev_temp,
           LAG(recordDate)  OVER (ORDER BY recordDate) AS prev_date,
           recordDate
    FROM Weather
) sub
WHERE temperature > prev_temp
  AND recordDate = prev_date + 1;
```

---

### 1661 — Average Time of Process per Machine

**Table:** Activity(machine_id, process_id, activity_type ['start','end'], timestamp)

**Ask:** For each machine, average time to complete a process = avg(end_timestamp - start_timestamp).

**Approach:** Self-join: join the table on same machine_id and process_id but different activity_type.

```sql
SELECT a.machine_id,
       ROUND(AVG(b.timestamp - a.timestamp)::NUMERIC, 3) AS processing_time
FROM   Activity a
JOIN   Activity b
    ON  a.machine_id   = b.machine_id
    AND a.process_id   = b.process_id
    AND a.activity_type = 'start'
    AND b.activity_type = 'end'
GROUP BY a.machine_id;
```

**Key:** Alias the table twice, match start with end, compute difference.

---

### 577 — Employee Bonus

**Tables:** Employee(empId, name, supervisor, salary), Bonus(empId, bonus)

**Ask:** Return name and bonus for employees with bonus < 1000 OR no bonus at all.

**Approach:** LEFT JOIN — employees without a bonus row won't appear in INNER JOIN.

```sql
SELECT e.name, b.bonus
FROM   Employee e
LEFT JOIN Bonus b ON e.empId = b.empId
WHERE  b.bonus < 1000
    OR b.bonus IS NULL;
```

---

### 1280 — Students and Examinations

**Tables:** Students(student_id, student_name), Subjects(subject_name), Examinations(student_id, subject_name)

**Ask:** For each student-subject pair, count how many times the student attended the exam (including 0 times).

**Approach:** CROSS JOIN Students × Subjects to get every possible pair, then LEFT JOIN to count actual attendances.

```sql
SELECT s.student_id,
       s.student_name,
       sub.subject_name,
       COUNT(e.student_id) AS attended_exams
FROM   Students s
CROSS JOIN Subjects sub
LEFT JOIN  Examinations e
    ON  e.student_id   = s.student_id
    AND e.subject_name = sub.subject_name
GROUP BY s.student_id, s.student_name, sub.subject_name
ORDER BY s.student_id, sub.subject_name;
```

**Key:** CROSS JOIN generates all possible (student, subject) pairs. COUNT(e.student_id) returns 0 when there's no match (because NULLs aren't counted).

---

### 570 — Managers with at Least 5 Direct Reports

**Table:** Employee(id, name, department, managerId)

**Ask:** Find managers who have at least 5 direct reports.

**Approach:** GROUP BY managerId to count reports, HAVING COUNT >= 5, then JOIN back to get names.

```sql
SELECT e.name
FROM   Employee e
JOIN (
    SELECT managerId
    FROM   Employee
    WHERE  managerId IS NOT NULL
    GROUP BY managerId
    HAVING COUNT(*) >= 5
) m ON e.id = m.managerId;
```

**Alternative (cleaner):**
```sql
SELECT e.name
FROM   Employee e
WHERE  e.id IN (
    SELECT managerId
    FROM   Employee
    GROUP BY managerId
    HAVING COUNT(*) >= 5
);
```

---

### 1934 — Confirmation Rate

**Tables:** Signups(user_id, time_stamp), Confirmations(user_id, time_stamp, action ['confirmed','timeout'])

**Ask:** For each user, return confirmation_rate = confirmed_messages / total_messages. If no messages, rate = 0. Round to 2 decimal places.

**Approach:** LEFT JOIN so users with no confirmations show NULL (treat as 0). Use AVG(CASE WHEN) trick.

```sql
SELECT s.user_id,
       ROUND(
           AVG(CASE WHEN c.action = 'confirmed' THEN 1.0 ELSE 0.0 END),
           2
       ) AS confirmation_rate
FROM   Signups s
LEFT JOIN Confirmations c ON s.user_id = c.user_id
GROUP BY s.user_id;
```

**Key trick:** `AVG(CASE WHEN condition THEN 1 ELSE 0 END)` computes the proportion of rows where the condition is true. When the LEFT JOIN yields all NULLs (no confirmations), AVG of all 0s = 0.

---

## Exam Quick Reference

| Scenario | Join Type |
|----------|-----------|
| Keep all rows from left table | LEFT JOIN |
| Only rows with matches in both | INNER JOIN |
| Find rows with NO match in other table | LEFT JOIN + WHERE right.col IS NULL |
| Every combination of two tables | CROSS JOIN |
| Compare rows within same table | Self JOIN (different aliases) |
| Match on date relationship | ON a.date = b.date + INTERVAL '1 day' |

---

## JOIN Order Mental Model

```
FROM   main_table          ← start here (usually the "complete" side)
LEFT JOIN lookup_table     ← add data where it exists
WHERE  lookup.col IS NULL  ← optional: keep only non-matching rows
```

Always join from the table you want ALL rows from, then LEFT JOIN to optional data.
