-- Title: Friend Requests II: Who Has the Most Friends
-- Source: LeetCode 602
-- Link: https://leetcode.com/problems/friend-requests-ii-who-has-the-most-friends/
-- Difficulty: Medium
-- Dialect: MySQL
-- Patterns: aggregation, strings-sets
-- Note: Count rows per requester and per accepter, UNION ALL the two counts, sum per id, and take the top one with LIMIT 1.

SELECT id,
    SUM(num) AS num
FROM
(
    SELECT requester_id AS id,
        COUNT(*) AS num
    FROM RequestAccepted AS ra
    GROUP BY requester_id
    UNION ALL
    SELECT accepter_id,
        COUNT(*) AS total
    FROM RequestAccepted AS ra
    GROUP BY accepter_id
) AS id_num
GROUP BY id
ORDER BY num DESC
LIMIT 1;
