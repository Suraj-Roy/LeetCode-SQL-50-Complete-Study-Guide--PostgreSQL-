-- ============================================================
-- 03 AGGREGATE FUNCTIONS — PostgreSQL Solutions
-- ============================================================

-- 620. Not Boring Movies
-- Odd id: id % 2 = 1; exclude 'boring'; sort by rating desc
SELECT *
FROM   Cinema
WHERE  id % 2 = 1
  AND  description != 'boring'
ORDER BY rating DESC;


-- 1251. Average Selling Price
-- Weighted average: SUM(price * units) / SUM(units)
-- BETWEEN checks purchase_date falls within the price period
SELECT p.product_id,
       COALESCE(
           ROUND(SUM(p.price * u.units)::NUMERIC / SUM(u.units), 2),
           0
       ) AS average_price
FROM   Prices p
LEFT JOIN UnitsSold u
    ON  p.product_id    = u.product_id
    AND u.purchase_date BETWEEN p.start_date AND p.end_date
GROUP BY p.product_id;


-- 1075. Project Employees I
-- Average experience per project
SELECT p.project_id,
       ROUND(AVG(e.experience_years)::NUMERIC, 2) AS average_years
FROM   Project p
JOIN   Employee e ON p.employee_id = e.employee_id
GROUP BY p.project_id;


-- 1633. Percentage of Users Attended a Contest
-- Scalar subquery for total user count
SELECT r.contest_id,
       ROUND(COUNT(r.user_id) * 100.0 / (SELECT COUNT(*) FROM Users), 2) AS percentage
FROM   Register r
GROUP BY r.contest_id
ORDER BY percentage DESC, contest_id ASC;


-- 1211. Queries Quality and Percentage
-- quality = AVG(rating/position)
-- poor_query_percentage = % of queries with rating < 3
SELECT query_name,
       ROUND(AVG(rating::NUMERIC / position), 2) AS quality,
       ROUND(
           AVG(CASE WHEN rating < 3 THEN 1.0 ELSE 0.0 END) * 100,
           2
       ) AS poor_query_percentage
FROM   Queries
WHERE  query_name IS NOT NULL
GROUP BY query_name;


-- 1193. Monthly Transactions I
-- Group by month string + country, conditional counts and sums
SELECT TO_CHAR(trans_date, 'YYYY-MM') AS month,
       country,
       COUNT(*)                        AS trans_count,
       COUNT(*) FILTER (WHERE state = 'approved') AS approved_count,
       SUM(amount)                     AS trans_total_amount,
       COALESCE(SUM(amount) FILTER (WHERE state = 'approved'), 0) AS approved_total_amount
FROM   Transactions
GROUP BY TO_CHAR(trans_date, 'YYYY-MM'), country;


-- 1174. Immediate Food Delivery II
-- Find first order per customer, check if it was immediate
WITH first_orders AS (
    SELECT customer_id, MIN(order_date) AS first_order_date
    FROM   Delivery
    GROUP BY customer_id
)
SELECT ROUND(
    AVG(CASE
        WHEN d.order_date = d.customer_pref_delivery_date THEN 1.0
        ELSE 0.0
    END) * 100,
    2
) AS immediate_percentage
FROM   Delivery d
JOIN   first_orders f
    ON  d.customer_id = f.customer_id
    AND d.order_date  = f.first_order_date;


-- 550. Game Play Analysis IV
-- Fraction of players who logged in the day after their first login
WITH first_login AS (
    SELECT player_id, MIN(event_date) AS first_date
    FROM   Activity
    GROUP BY player_id
)
SELECT ROUND(
    COUNT(DISTINCT a.player_id)::NUMERIC
    / (SELECT COUNT(DISTINCT player_id) FROM Activity),
    2
) AS fraction
FROM   Activity a
JOIN   first_login f
    ON  a.player_id  = f.player_id
    AND a.event_date = f.first_date + INTERVAL '1 day';
