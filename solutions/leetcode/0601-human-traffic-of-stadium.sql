-- Title: Human Traffic of Stadium
-- Source: LeetCode 601
-- Link: https://leetcode.com/problems/human-traffic-of-stadium/
-- Difficulty: Hard
-- Dialect: MySQL
-- Patterns: cte, ranking
-- Note: Gaps-and-islands: subtract ROW_NUMBER from id so consecutive ids share a group key, then keep groups with at least 3 rows.

WITH cte AS
(
    SELECT s.id,
            s.visit_date,
            s.people,
            s.id - ROW_NUMBER() OVER(ORDER BY visit_date) AS grp
    FROM Stadium AS s
        WHERE s.people >= 100
),
cte_final AS
(
    SELECT id,
        visit_date,
        people,
        COUNT(*) OVER(PARTITION BY grp) AS cnt
    FROM cte
)
SELECT id,
    visit_date,
    people
FROM cte_final
WHERE cnt >= 3
ORDER BY visit_date;
