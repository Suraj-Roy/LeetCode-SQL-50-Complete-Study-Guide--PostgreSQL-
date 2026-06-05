-- ============================================================
-- 04 SORTING AND GROUPING — PostgreSQL Solutions
-- ============================================================

-- 2356. Number of Unique Subjects Taught by Each Teacher
-- DISTINCT because same subject can appear in multiple depts
SELECT teacher_id,
       COUNT(DISTINCT subject_id) AS cnt
FROM   Teacher
GROUP BY teacher_id;


-- 1141. User Activity for the Past 30 Days I
-- 30-day window ending 2019-07-27 (inclusive)
SELECT activity_date           AS day,
       COUNT(DISTINCT user_id) AS active_users
FROM   Activity
WHERE  activity_date > DATE '2019-06-27'
  AND  activity_date <= DATE '2019-07-27'
GROUP BY activity_date;


-- 1070. Product Sales Analysis III
-- First year per product: find min year then join back
SELECT s.product_id,
       s.year AS first_year,
       s.quantity,
       s.price
FROM   Sales s
JOIN (
    SELECT product_id, MIN(year) AS min_year
    FROM   Sales
    GROUP BY product_id
) sub ON s.product_id = sub.product_id
     AND s.year       = sub.min_year;


-- 596. Classes More Than 5 Students
-- HAVING filters groups with fewer than 5 students
SELECT class
FROM   Courses
GROUP BY class
HAVING COUNT(student) >= 5;


-- 1729. Find Followers Count
SELECT user_id,
       COUNT(follower_id) AS followers_count
FROM   Followers
GROUP BY user_id
ORDER BY user_id ASC;


-- 619. Biggest Single Number
-- Find numbers that appear exactly once, then take MAX
-- MAX of empty set returns NULL automatically
SELECT MAX(num) AS num
FROM (
    SELECT num
    FROM   MyNumbers
    GROUP BY num
    HAVING COUNT(num) = 1
) singles;
