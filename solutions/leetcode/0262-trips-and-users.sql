-- Title: Trips and Users
-- Source: LeetCode 262
-- Link: https://leetcode.com/problems/trips-and-users/
-- Difficulty: Hard
-- Dialect: MySQL
-- Patterns: aggregation, case
-- Note: Filter to unbanned users, group by day, and average a CASE flag for cancelled status to get the rate (the CTE reuses the table name users).

WITH users AS
(
    SELECT a.Users_id
    FROM users AS a
    WHERE a.Banned = 'No'
)

SELECT t.Request_at AS Day
, ROUND(AVG(CASE WHEN Status LIKE '%cancel%' THEN 1 ELSE 0 END),2) AS 'Cancellation Rate'
FROM trips AS t
WHERE t.Client_Id IN (SELECT Users_id FROM users)
AND t.Driver_id IN (SELECT Users_id FROM users)
AND t.Request_at BETWEEN '2013-10-01' AND '2013-10-03'
GROUP BY t.Request_at;
