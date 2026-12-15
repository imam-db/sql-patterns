-- Title: FAANG Stock Min-Max (Part 1)
-- Source: DataLemur
-- Link: https://datalemur.com/questions/sql-bloomberg-stock-min-max-1
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: self-join, ranking
-- Note: Rank prices ascending and descending per ticker, then self-join the ranked CTE to pair the top rank with the bottom rank.

WITH query AS
(
SELECT ticker,
  TO_CHAR(date,'Mon-YYYY') AS mth,
  open,
  RANK() OVER(PARTITION BY ticker ORDER BY open DESC) AS rankdesc,
  RANK() OVER(PARTITION BY ticker ORDER BY open) AS rankasc
FROM stock_prices
)
SELECT qh.ticker,
  qh.mth AS highest_mth,
  qh.open AS highest_open,
  ql.mth AS lowest_mth,
  ql.open AS lowest_open
FROM query AS qh
INNER JOIN query AS ql
ON qh.ticker = ql.ticker
AND qh.rankdesc = ql.rankasc
WHERE qh.rankdesc =1;
