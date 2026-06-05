-- ============================================================
-- 05 ADVANCED SELECT AND JOINS — PostgreSQL Solutions
-- ============================================================

-- 1731. The Number of Employees Which Report to Each Employee
-- Self-join: manager's employee_id = employee's reports_to
SELECT m.employee_id,
       m.name,
       COUNT(e.employee_id)  AS reports_count,
       ROUND(AVG(e.age))     AS average_age
FROM   Employees m
JOIN   Employees e ON e.reports_to = m.employee_id
GROUP BY m.employee_id, m.name
ORDER BY m.employee_id;


-- 1789. Primary Department for Each Employee
-- Primary flag = Y → that department; only 1 dept → that department
SELECT employee_id, department_id
FROM   Employee
WHERE  primary_flag = 'Y'
    OR employee_id IN (
        SELECT employee_id
        FROM   Employee
        GROUP BY employee_id
        HAVING COUNT(*) = 1
    );


-- 610. Triangle Judgement
-- Triangle inequality: all three pairwise sums must exceed the third side
SELECT x, y, z,
       CASE
           WHEN x + y > z AND y + z > x AND x + z > y THEN 'Yes'
           ELSE 'No'
       END AS triangle
FROM   Triangle;


-- 180. Consecutive Numbers
-- LAG approach: compare current num with the two rows before it
SELECT DISTINCT num AS ConsecutiveNums
FROM (
    SELECT num,
           LAG(num, 1) OVER (ORDER BY id) AS prev1,
           LAG(num, 2) OVER (ORDER BY id) AS prev2
    FROM   Logs
) t
WHERE num = prev1 AND num = prev2;

-- Alternative: three-way self-join (works when IDs are consecutive)
-- SELECT DISTINCT l1.num AS ConsecutiveNums
-- FROM   Logs l1
-- JOIN   Logs l2 ON l2.id = l1.id + 1 AND l2.num = l1.num
-- JOIN   Logs l3 ON l3.id = l1.id + 2 AND l3.num = l1.num;


-- 1164. Product Price at a Given Date
-- Most recent price on or before 2019-08-16; default = 10 if none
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


-- 1204. Last Person to Fit in the Bus
-- Running sum of weight; find last person where cumulative <= 1000
SELECT person_name
FROM (
    SELECT person_name,
           SUM(weight) OVER (ORDER BY turn) AS cumulative_weight
    FROM   Queue
) t
WHERE  cumulative_weight <= 1000
ORDER BY cumulative_weight DESC
LIMIT 1;


-- 1907. Count Salary Categories
-- UNION ALL guarantees all 3 categories appear (even with 0 count)
SELECT 'Low Salary'     AS category, COUNT(*) AS accounts_count
FROM   Accounts WHERE income < 20000

UNION ALL

SELECT 'Average Salary' AS category, COUNT(*) AS accounts_count
FROM   Accounts WHERE income >= 20000 AND income <= 50000

UNION ALL

SELECT 'High Salary'    AS category, COUNT(*) AS accounts_count
FROM   Accounts WHERE income > 50000;
