-- Title: Page With No Likes
-- Source: DataLemur
-- Link: https://datalemur.com/questions/sql-page-with-no-likes
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: anti-join
-- Note: LEFT JOIN likes onto pages, GROUP BY page, and keep pages whose like count is zero.

SELECT p.page_id
FROM pages AS P
LEFT JOIN page_likes AS pl
  ON p.page_id = pl.page_id
GROUP BY p.page_id
HAVING COUNT(pl.*) = 0;
