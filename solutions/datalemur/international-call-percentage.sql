-- Title: International Call Percentage
-- Source: DataLemur
-- Link: https://datalemur.com/questions/international-call-percentage
-- Difficulty: Medium
-- Dialect: PostgreSQL
-- Patterns: case, self-join
-- Note: Join phone_info twice (caller and receiver), flag country mismatches with CASE, and AVG the flag as a percentage.

SELECT ROUND(AVG(CASE WHEN pi.country_id <> pi2.country_id
                    THEN 1 ELSE 0 END)*100,1) AS international_calls_pct
FROM phone_calls AS pc
INNER JOIN phone_info AS pi
  ON pc.caller_id = pi.caller_id
INNER JOIN phone_info AS pi2
  ON pc.receiver_id = pi2.caller_id;
