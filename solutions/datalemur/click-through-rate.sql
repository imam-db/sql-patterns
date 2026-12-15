-- Title: App Click-through Rate (CTR)
-- Source: DataLemur
-- Link: https://datalemur.com/questions/click-through-rate
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: aggregation, case
-- Note: Conditional aggregation: count clicks and impressions with SUM(CASE ...), divide as decimals per app, filtered to one year.

SELECT app_id
        , ROUND(SUM(CASE WHEN event_type = 'click' THEN 1 ELSE 0 END) /
            SUM(CASE WHEN event_type = 'impression' THEN 1 ELSE 0 END)::decimal * 100,2) AS ctr
FROM events
WHERE EXTRACT(YEAR FROM timestamp) = '2022'
GROUP BY app_id;
