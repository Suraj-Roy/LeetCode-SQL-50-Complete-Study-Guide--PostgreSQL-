-- ============================================================
-- 02 BASIC JOINS — PostgreSQL Solutions
-- ============================================================

-- 1378. Replace Employee ID With The Unique Identifier
-- LEFT JOIN: keep all employees, unique_id is NULL if no match
SELECT eu.unique_id, e.name
FROM   Employees e
LEFT JOIN EmployeeUNI eu ON e.id = eu.id;


-- 1068. Product Sales Analysis I
-- INNER JOIN: every sale has a product
SELECT p.product_name, s.year, s.price
FROM   Sales s
JOIN   Product p ON s.product_id = p.product_id;


-- 1581. Customer Who Visited but Did Not Make Any Transactions
-- LEFT JOIN + IS NULL = anti-join pattern
SELECT v.customer_id,
       COUNT(*) AS count_no_trans
FROM   Visits v
LEFT JOIN Transactions t ON v.visit_id = t.visit_id
WHERE  t.transaction_id IS NULL
GROUP BY v.customer_id;


-- 197. Rising Temperature
-- Self-join: pair each day with the previous day
SELECT w1.id
FROM   Weather w1
JOIN   Weather w2
    ON w1.recordDate = w2.recordDate + INTERVAL '1 day'
WHERE  w1.temperature > w2.temperature;


-- 1661. Average Time of Process per Machine
-- Self-join: match 'start' row with 'end' row for same machine+process
SELECT a.machine_id,
       ROUND(AVG(b.timestamp - a.timestamp)::NUMERIC, 3) AS processing_time
FROM   Activity a
JOIN   Activity b
    ON  a.machine_id    = b.machine_id
    AND a.process_id    = b.process_id
    AND a.activity_type = 'start'
    AND b.activity_type = 'end'
GROUP BY a.machine_id;


-- 577. Employee Bonus
-- LEFT JOIN to include employees with no bonus row
SELECT e.name, b.bonus
FROM   Employee e
LEFT JOIN Bonus b ON e.empId = b.empId
WHERE  b.bonus < 1000
    OR b.bonus IS NULL;


-- 1280. Students and Examinations
-- CROSS JOIN generates all student-subject pairs
-- LEFT JOIN to count actual attendances (0 if none)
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


-- 570. Managers with at Least 5 Direct Reports
-- Find managers via GROUP BY + HAVING, then JOIN to get name
SELECT e.name
FROM   Employee e
JOIN (
    SELECT managerId
    FROM   Employee
    WHERE  managerId IS NOT NULL
    GROUP BY managerId
    HAVING COUNT(*) >= 5
) m ON e.id = m.managerId;


-- 1934. Confirmation Rate
-- LEFT JOIN so users with zero confirmations show as 0 rate
-- AVG(CASE WHEN) is the cleanest way to compute a proportion
SELECT s.user_id,
       ROUND(
           AVG(CASE WHEN c.action = 'confirmed' THEN 1.0 ELSE 0.0 END),
           2
       ) AS confirmation_rate
FROM   Signups s
LEFT JOIN Confirmations c ON s.user_id = c.user_id
GROUP BY s.user_id;
