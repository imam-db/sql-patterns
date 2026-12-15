-- Title: Delete Duplicate Emails
-- Source: LeetCode 196
-- Link: https://leetcode.com/problems/delete-duplicate-emails/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation, anti-join
-- Note: Find the smallest id per email with GROUP BY and MIN, then delete every row whose id is NOT IN that set.

DELETE
FROM Person
WHERE Id
NOT IN
(
    SELECT p.Id
    FROM
    (
        SELECT Email, MIN(Id) AS Id
        FROM Person
        GROUP BY Email
    ) AS p
);
