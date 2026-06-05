-- ============================================================
-- 06 SUBQUERIES — PostgreSQL Solutions
-- ============================================================

-- 1978. Employees Whose Manager Left the Company
-- manager_id not in current employee list = manager has left
SELECT employee_id
FROM   Employees
WHERE  salary < 30000
  AND  manager_id IS NOT NULL
  AND  manager_id NOT IN (
      SELECT employee_id FROM Employees
  )
ORDER BY employee_id;


-- 626. Exchange Seats
-- Swap odd↔even IDs; if last seat is odd, keep it
SELECT
    CASE
        WHEN id % 2 = 1 AND id + 1 <= (SELECT COUNT(*) FROM Seat) THEN id + 1
        WHEN id % 2 = 0 THEN id - 1
        ELSE id
    END AS id,
    student
FROM  Seat
ORDER BY id;

-- Alternative using LEAD/LAG:
-- SELECT id,
--        CASE
--            WHEN id % 2 = 1 THEN COALESCE(LEAD(student) OVER (ORDER BY id), student)
--            ELSE LAG(student) OVER (ORDER BY id)
--        END AS student
-- FROM Seat
-- ORDER BY id;


-- 1341. Movie Rating
-- Two independent queries combined with UNION ALL
-- Query 1: user with most ratings (alphabetical tiebreak)
-- Query 2: movie with highest avg rating in Feb 2020 (alphabetical tiebreak)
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
    WHERE  DATE_TRUNC('month', mr.created_at::DATE) = '2020-02-01'
    GROUP BY m.title
    ORDER BY AVG(mr.rating) DESC, m.title ASC
    LIMIT 1
);


-- 1321. Restaurant Growth
-- 7-day rolling window sum and average; skip first 6 days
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


-- 602. Friend Requests II: Who Has the Most Friends
-- Each accepted request = friendship for both parties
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


-- 585. Investments in 2016
-- Condition 1: tiv_2015 shared with at least one other policyholder
-- Condition 2: unique (lat, lon) location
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


-- 185. Department Top Three Salaries
-- DENSE_RANK within each department; keep rank <= 3
WITH ranked AS (
    SELECT e.name      AS Employee,
           d.name      AS Department,
           e.salary,
           DENSE_RANK() OVER (PARTITION BY e.departmentId ORDER BY e.salary DESC) AS rnk
    FROM   Employee e
    JOIN   Department d ON e.departmentId = d.id
)
SELECT Department, Employee, salary
FROM   ranked
WHERE  rnk <= 3;
