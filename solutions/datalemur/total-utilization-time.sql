-- Title: Server Utilization Time
-- Source: DataLemur
-- Link: https://datalemur.com/questions/total-utilization-time
-- Difficulty: Hard
-- Dialect: PostgreSQL
-- Patterns: offset, dates
-- Note: LEAD pairs each start with the next event time; sum the intervals for start rows and extract whole days with JUSTIFY_HOURS.

WITH q AS
(
    SELECT su.server_id,
        su.session_status,
        su.status_time AS start_time,
        LEAD(status_time) OVER (PARTITION BY server_id ORDER BY status_time) AS stop_time
    FROM server_utilization AS su
)
SELECT DATE_PART('days',JUSTIFY_HOURS(SUM(stop_time - start_time))) AS total_uptime_days
FROM q
WHERE session_status = 'start';
