-- Title: Patients With a Condition
-- Source: LeetCode 1527
-- Link: https://leetcode.com/problems/patients-with-a-condition/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: strings-sets
-- Note: LIKE patterns match a code prefix at the start of the text or after a space.

SELECT patient_id,
  patient_name,
  conditions
FROM Patients
WHERE conditions LIKE 'DIAB1%' OR
  conditions LIKE '% DIAB1%';
