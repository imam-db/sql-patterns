-- Title: Rising Temperature
-- Source: LeetCode 197
-- Link: https://leetcode.com/problems/rising-temperature/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: self-join, dates
-- Note: Self-join the table on a one-day DATEDIFF and compare the two temperature values.

SELECT wa.id
FROM Weather AS wa
INNER JOIN Weather AS wb
    ON wa.Temperature > wb.Temperature
    AND DATEDIFF(wa.recordDate, wb.recordDate) = 1;
