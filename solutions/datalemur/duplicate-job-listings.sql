-- Title: Duplicate Job Listings
-- Source: DataLemur
-- Link: https://datalemur.com/questions/duplicate-job-listings
-- Difficulty: Easy
-- Dialect: PostgreSQL
-- Patterns: ranking
-- Note: RANK listings within each company and title, then count the rows ranked after the first as duplicates.

WITH duplicates AS
(
SELECT company_id, title , RANK() OVER(PARTITION BY company_id, title ORDER BY job_id) AS ranking1
FROM job_listings
)

SELECT COUNT(*) AS duplicate_jobs
FROM duplicates
WHERE ranking1 > 1;
