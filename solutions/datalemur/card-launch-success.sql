-- Title: Card Launch Success
-- Source: DataLemur
-- Link: https://datalemur.com/questions/card-launch-success
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: aggregation, ranking
-- Note: Sum issuance per card and month, RANK months per card by date, and keep each card's first month.

WITH total_monthly_issued
AS
(
  SELECT mci.card_name,
    mci.issue_year,
    mci.issue_month,
    SUM(issued_amount) AS issued_amount,
    RANK() OVER(PARTITION BY card_name ORDER BY issue_year, issue_month) AS ranking
  FROM monthly_cards_issued AS mci
  GROUP BY mci.card_name,
    mci.issue_year,
    mci.issue_month
)
SELECT card_name,
  issued_amount
FROM total_monthly_issued
WHERE ranking = 1
ORDER BY issued_amount DESC;
