-- Title: Daily Leads and Partners
-- Source: LeetCode 1693
-- Link: https://leetcode.com/problems/daily-leads-and-partners/
-- Difficulty: Easy
-- Dialect: MySQL
-- Patterns: aggregation
-- Note: GROUP BY date and make, with COUNT DISTINCT on two id columns.

SELECT date_id,
    make_name,
    COUNT(DISTINCT lead_id) AS unique_leads,
    COUNT(DISTINCT partner_id) AS unique_partners
FROM DailySales
GROUP BY date_id,
    make_name;
