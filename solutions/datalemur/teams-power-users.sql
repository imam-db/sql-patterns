-- Title: Teams Power Users
-- Source: DataLemur
-- Link: https://datalemur.com/questions/teams-power-users
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: aggregation
-- Note: Count messages per sender within the date range, sort descending, and LIMIT to the top two.

WITH messages_per_user AS
(
    SELECT sender_id,
        COUNT(message_id) AS total_messages
    FROM messages
    WHERE sent_date BETWEEN '2022-08-01' AND '2022-08-31'
    GROUP BY sender_id
)
SELECT sender_id,
    total_messages
FROM messages_per_user
ORDER BY total_messages DESC
LIMIT 2;
