-- ============================================================
-- 01 SELECT — PostgreSQL Solutions
-- ============================================================

-- 1757. Recyclable and Low Fat Products
-- Both conditions must hold (AND)
SELECT product_id
FROM   Products
WHERE  low_fats = 'Y'
  AND  recyclable = 'Y';


-- 584. Find Customer Referee
-- Must include rows where referee_id IS NULL (they have no referrer at all)
SELECT name
FROM   Customer
WHERE  referee_id != 2
    OR referee_id IS NULL;


-- 595. Big Countries
-- Either area OR population qualifies
SELECT name, population, area
FROM   World
WHERE  area >= 3000000
    OR population >= 25000000;


-- 1148. Article Views I
-- author_id = viewer_id means the author viewed their own article
-- DISTINCT because same author can appear multiple times
SELECT DISTINCT author_id AS id
FROM   Views
WHERE  author_id = viewer_id
ORDER BY author_id ASC;


-- 1683. Invalid Tweets
-- LENGTH() counts characters; strictly greater than 15
SELECT tweet_id
FROM   Tweets
WHERE  LENGTH(content) > 15;
