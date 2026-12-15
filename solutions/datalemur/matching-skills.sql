-- Title: Data Science Skills
-- Source: DataLemur
-- Link: https://datalemur.com/questions/matching-skills
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: aggregation
-- Note: Filter to the three required skills, GROUP BY candidate, and keep those with all three via HAVING COUNT.

SELECT candidate_id
FROM candidates
WHERE skill IN ( 'Python' , 'Tableau' , 'PostgreSQL' )
GROUP BY candidate_id
HAVING COUNT(*) > 2
ORDER BY candidate_id;
