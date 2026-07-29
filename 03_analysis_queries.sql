-- ============================================================
-- Hospital Patient Admissions & Readmission Analysis
-- Business-question SQL queries
-- ============================================================

USE hospital_analytics;

-- 1) Overall 30-day readmission rate
SELECT
    COUNT(*) AS total_admissions,
    SUM(CASE WHEN readmitted_within_30_days = 'Yes' THEN 1 ELSE 0 END) AS readmissions,
    ROUND(100.0 * SUM(CASE WHEN readmitted_within_30_days = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS readmission_rate_pct
FROM admissions;

-- 2) Readmission rate by department (highlights problem departments)
SELECT
    department,
    COUNT(*) AS total_admissions,
    SUM(CASE WHEN readmitted_within_30_days = 'Yes' THEN 1 ELSE 0 END) AS readmissions,
    ROUND(100.0 * SUM(CASE WHEN readmitted_within_30_days = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS readmission_rate_pct
FROM admissions
GROUP BY department
ORDER BY readmission_rate_pct DESC;

-- 3) Average length of stay and cost by department
SELECT
    department,
    ROUND(AVG(length_of_stay), 1) AS avg_length_of_stay,
    ROUND(AVG(total_cost_inr), 0) AS avg_cost_inr,
    ROUND(SUM(total_cost_inr), 0) AS total_revenue_inr
FROM admissions
GROUP BY department
ORDER BY total_revenue_inr DESC;

-- 4) Monthly admission trend (for a line chart)
SELECT
    DATE_FORMAT(admission_date, '%Y-%m') AS admission_month,
    COUNT(*) AS total_admissions,
    SUM(CASE WHEN readmitted_within_30_days = 'Yes' THEN 1 ELSE 0 END) AS readmissions
FROM admissions
GROUP BY admission_month
ORDER BY admission_month;

-- 5) Readmission rate by age group
SELECT
    CASE
        WHEN p.age < 18 THEN '0-17'
        WHEN p.age BETWEEN 18 AND 35 THEN '18-35'
        WHEN p.age BETWEEN 36 AND 55 THEN '36-55'
        WHEN p.age BETWEEN 56 AND 70 THEN '56-70'
        ELSE '71+'
    END AS age_group,
    COUNT(*) AS total_admissions,
    ROUND(100.0 * SUM(CASE WHEN a.readmitted_within_30_days = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS readmission_rate_pct
FROM admissions a
JOIN patients p ON a.patient_id = p.patient_id
GROUP BY age_group
ORDER BY age_group;

-- 6) Top 10 diagnoses driving readmissions
SELECT
    diagnosis,
    COUNT(*) AS total_admissions,
    SUM(CASE WHEN readmitted_within_30_days = 'Yes' THEN 1 ELSE 0 END) AS readmissions,
    ROUND(100.0 * SUM(CASE WHEN readmitted_within_30_days = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS readmission_rate_pct
FROM admissions
GROUP BY diagnosis
HAVING total_admissions >= 20
ORDER BY readmission_rate_pct DESC
LIMIT 10;

-- 7) Insurance type vs average cost and readmission rate
SELECT
    p.insurance_type,
    COUNT(*) AS total_admissions,
    ROUND(AVG(a.total_cost_inr), 0) AS avg_cost_inr,
    ROUND(100.0 * SUM(CASE WHEN a.readmitted_within_30_days = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS readmission_rate_pct
FROM admissions a
JOIN patients p ON a.patient_id = p.patient_id
GROUP BY p.insurance_type
ORDER BY readmission_rate_pct DESC;

-- 8) State-wise patient load (for a map visual in Power BI)
SELECT
    p.state,
    COUNT(*) AS total_admissions,
    COUNT(DISTINCT a.patient_id) AS unique_patients
FROM admissions a
JOIN patients p ON a.patient_id = p.patient_id
GROUP BY p.state
ORDER BY total_admissions DESC;

-- 9) Patients with the most admissions (frequent flyers -> care management targets)
SELECT
    p.patient_id,
    p.patient_name,
    COUNT(*) AS num_admissions,
    SUM(CASE WHEN a.readmitted_within_30_days = 'Yes' THEN 1 ELSE 0 END) AS num_readmissions
FROM admissions a
JOIN patients p ON a.patient_id = p.patient_id
GROUP BY p.patient_id, p.patient_name
HAVING num_admissions > 1
ORDER BY num_admissions DESC
LIMIT 15;

-- 10) Length-of-stay outliers using a window function
SELECT
    admission_id,
    patient_id,
    department,
    length_of_stay,
    ROUND(AVG(length_of_stay) OVER (PARTITION BY department), 1) AS dept_avg_los,
    length_of_stay - ROUND(AVG(length_of_stay) OVER (PARTITION BY department), 1) AS diff_from_avg
FROM admissions
ORDER BY diff_from_avg DESC
LIMIT 20;

-- 11) Running total of monthly admissions (window function, good for a trend KPI)
SELECT
    admission_month,
    total_admissions,
    SUM(total_admissions) OVER (ORDER BY admission_month) AS running_total_admissions
FROM (
    SELECT DATE_FORMAT(admission_date, '%Y-%m') AS admission_month, COUNT(*) AS total_admissions
    FROM admissions
    GROUP BY admission_month
) monthly
ORDER BY admission_month;

-- 12) Rank departments by readmission rate (window function)
SELECT
    department,
    readmission_rate_pct,
    RANK() OVER (ORDER BY readmission_rate_pct DESC) AS readmission_rank
FROM (
    SELECT
        department,
        ROUND(100.0 * SUM(CASE WHEN readmitted_within_30_days = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS readmission_rate_pct
    FROM admissions
    GROUP BY department
) dept_stats;
