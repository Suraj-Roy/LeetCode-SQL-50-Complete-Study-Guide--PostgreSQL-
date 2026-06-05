-- ============================================================
-- 07 STRING / REGEX / CLAUSE — PostgreSQL Solutions
-- ============================================================

-- 1667. Fix Names in a Table
-- First letter uppercase, rest lowercase
SELECT user_id,
       CONCAT(UPPER(LEFT(name, 1)), LOWER(SUBSTRING(name, 2))) AS name
FROM   Users
ORDER BY user_id;

-- PostgreSQL shortcut using INITCAP:
-- SELECT user_id, INITCAP(LOWER(name)) AS name FROM Users ORDER BY user_id;


-- 1527. Patients With a Condition
-- DIAB1 as first code: 'DIAB1%'; or after a space: '% DIAB1%'
SELECT patient_id, patient_name, conditions
FROM   Patients
WHERE  conditions LIKE 'DIAB1%'
    OR conditions LIKE '% DIAB1%';

-- Regex alternative:
-- WHERE conditions ~ '(^| )DIAB1'


-- 196. Delete Duplicate Emails
-- Keep only the minimum id per email; delete the rest
DELETE FROM Person
WHERE id NOT IN (
    SELECT MIN(id)
    FROM   Person
    GROUP BY email
);

-- Alternative using USING (PostgreSQL-specific):
-- DELETE FROM Person p1
-- USING Person p2
-- WHERE p1.email = p2.email AND p1.id > p2.id;


-- 176. Second Highest Salary
-- MAX below the maximum; returns NULL automatically if only one distinct value
SELECT MAX(salary) AS SecondHighestSalary
FROM   Employee
WHERE  salary < (SELECT MAX(salary) FROM Employee);

-- Alternative using scalar subquery with OFFSET:
-- SELECT (
--     SELECT DISTINCT salary FROM Employee
--     ORDER BY salary DESC
--     LIMIT 1 OFFSET 1
-- ) AS SecondHighestSalary;


-- 1484. Group Sold Products By The Date
-- STRING_AGG with DISTINCT and ORDER BY for alphabetical, comma-separated list
SELECT sell_date,
       COUNT(DISTINCT product)                           AS num_sold,
       STRING_AGG(DISTINCT product, ',' ORDER BY product) AS products
FROM   Activities
GROUP BY sell_date
ORDER BY sell_date;


-- 627. Swap Salary
-- Single UPDATE: swap 'm' and 'f' using CASE
UPDATE Salary
SET sex = CASE
    WHEN sex = 'm' THEN 'f'
    ELSE 'm'
END;


-- 1327. List the Products Ordered in a Period
-- February 2020: >= Feb 1 AND < Mar 1; then SUM units per product
SELECT p.product_name,
       SUM(o.unit) AS unit
FROM   Products p
JOIN   Orders o ON p.product_id = o.product_id
WHERE  o.order_date >= '2020-02-01'
  AND  o.order_date <  '2020-03-01'
GROUP BY p.product_name
HAVING SUM(o.unit) >= 100;


-- 1517. Find Users With Valid E-Mails
-- First char must be letter; then letters/digits/underscore/period/dash; then @leetcode.com
SELECT user_id, name, mail
FROM   Users
WHERE  mail ~ '^[a-zA-Z][a-zA-Z0-9_.\-]*@leetcode\.com$';
