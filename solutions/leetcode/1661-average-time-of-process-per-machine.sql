-- Title: Average Time of Process per Machine
-- Source: LeetCode 1661
-- Link: https://leetcode.com/problems/average-time-of-process-per-machine/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation, cte
-- Note: Split start and end events into two CTEs, join on machine and process, and average the time difference per machine.

WITH act_start AS
(
    SELECT machine_id,
        process_id,
        timestamp
    FROM Activity
    WHERE activity_type = 'start'

),
act_end AS
(
    SELECT machine_id,
        process_id,
        timestamp
    FROM Activity
    WHERE activity_type = 'end'
)
SELECT aend.machine_id,
    ROUND(SUM(aend.timestamp - astart.timestamp) / COUNT(*), 3) AS processing_time
FROM act_end AS aend
INNER JOIN act_start AS astart
ON aend.machine_id = astart.machine_id
AND aend.process_id = astart.process_id
GROUP BY aend.machine_id;
