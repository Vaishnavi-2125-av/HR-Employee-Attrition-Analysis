/*
PROJECT: HR Employee Attrition Analysis using SQL
DATABASE: hr_analytics
TABLE: employees
TOOL: MySQL Workbench

DATASET NOTE:
This project uses the IBM HR Analytics Employee Attrition & Performance
sample dataset. It is a synthetic/sample dataset and should not be
presented as confidential real-world employee records.

HOW TO USE:
1. Open this file in MySQL Workbench.
2. Select the hr_analytics schema (or uncomment the USE statement below).
3. Confirm that the imported table is named `employees`.
4. Run each numbered query separately to review the results.

IMPORTANT:
- The salary bands and experience/age groups are analyst-defined.
- Attrition rates are descriptive associations, not proof of causation.
*/

-- USE hr_analytics;

-- ============================================================
-- 0. DATASET CHECKS
-- ============================================================

-- 0.1 Check the number of records
SELECT COUNT(*) AS total_employees
FROM employees;

-- 0.2 Inspect table columns
DESCRIBE employees;


-- ============================================================
-- 1. OVERALL EMPLOYEE ATTRITION
-- Concepts: COUNT, conditional aggregation, ROUND
-- ============================================================

SELECT
    COUNT(CASE WHEN Attrition = 'Yes' THEN 1 END) AS employees_left,
    COUNT(*) AS total_employees,
    ROUND(
        COUNT(CASE WHEN Attrition = 'Yes' THEN 1 END) * 100.0
        / COUNT(*),
        2
    ) AS attrition_rate
FROM employees;


-- ============================================================
-- 2. TOP 5 JOB ROLES BY NUMBER OF EMPLOYEES WHO LEFT
-- Concepts: WHERE, GROUP BY, COUNT, ORDER BY, LIMIT
-- ============================================================

SELECT
    JobRole,
    COUNT(*) AS employees_left
FROM employees
WHERE Attrition = 'Yes'
GROUP BY JobRole
ORDER BY employees_left DESC
LIMIT 5;


-- ============================================================
-- 3. EMPLOYEES WHO LEFT AND EARNED BELOW-AVERAGE INCOME
-- Concepts: scalar subquery, filtering, ORDER BY
-- ============================================================

SELECT
    EmployeeNumber,
    JobRole,
    MonthlyIncome
FROM employees
WHERE Attrition = 'Yes'
  AND MonthlyIncome < (
      SELECT AVG(MonthlyIncome)
      FROM employees
  )
ORDER BY MonthlyIncome ASC;


-- ============================================================
-- 4. ATTRITION BY YEARS AT COMPANY
-- Concepts: CASE WHEN, conditional aggregation, GROUP BY
-- ============================================================

SELECT
    CASE
        WHEN YearsAtCompany < 2 THEN 'Less than 2 years'
        WHEN YearsAtCompany BETWEEN 2 AND 5 THEN '2-5 years'
        WHEN YearsAtCompany BETWEEN 6 AND 10 THEN '6-10 years'
        ELSE 'Above 10 years'
    END AS experience_group,
    COUNT(*) AS total_employees,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
    ROUND(
        SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0
        / COUNT(*),
        2
    ) AS attrition_rate
FROM employees
GROUP BY experience_group
ORDER BY attrition_rate DESC;


-- ============================================================
-- 5. ATTRITION BY AGE GROUP
-- Concepts: CASE WHEN, conditional aggregation, GROUP BY
-- NOTE: This query expects the column to be named `Age`.
-- If the imported column still has a BOM-prefixed name such as
-- `ï»¿Age`, rename it first or replace `Age` below with its
-- exact imported column name.
-- ============================================================

SELECT
    CASE
        WHEN Age < 25 THEN 'Below 25'
        WHEN Age BETWEEN 25 AND 34 THEN '25-34'
        WHEN Age BETWEEN 35 AND 44 THEN '35-44'
        WHEN Age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55 and above'
    END AS age_group,
    COUNT(*) AS total_employees,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
    ROUND(
        SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0
        / COUNT(*),
        2
    ) AS attrition_rate
FROM employees
GROUP BY age_group
ORDER BY attrition_rate DESC;


-- ============================================================
-- 6. ATTRITION BY JOB ROLE
-- Concepts: GROUP BY, conditional aggregation, percentage
-- ============================================================

SELECT
    JobRole,
    COUNT(*) AS total_employees,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
    ROUND(
        SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0
        / COUNT(*),
        2
    ) AS attrition_rate
FROM employees
GROUP BY JobRole
ORDER BY attrition_rate DESC;


-- ============================================================
-- 7. DEPARTMENTS WITH ATTRITION ABOVE THE COMPANY AVERAGE
-- Concepts: CTEs, CROSS JOIN, comparison/filtering
-- Requires MySQL 8.0 or later.
-- ============================================================

WITH department_attrition AS (
    SELECT
        Department,
        COUNT(*) AS total_employees,
        SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
        ROUND(
            SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0
            / COUNT(*),
            2
        ) AS attrition_rate
    FROM employees
    GROUP BY Department
),
overall_attrition AS (
    SELECT
        COUNT(*) AS total_employees,
        SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)
            * 100.0 / COUNT(*) AS overall_rate
    FROM employees
)
SELECT
    d.Department,
    d.total_employees,
    d.employees_left,
    d.attrition_rate,
    ROUND(o.overall_rate, 2) AS overall_attrition_rate
FROM department_attrition AS d
CROSS JOIN overall_attrition AS o
WHERE d.attrition_rate > o.overall_rate
ORDER BY d.attrition_rate DESC;


-- ============================================================
-- 8. RANK JOB ROLES BY ATTRITION RATE
-- Concepts: correlated subquery, derived tables, ranking
-- This version avoids window functions and is compatible with
-- older MySQL versions that support derived tables.
-- ============================================================

SELECT
    a.JobRole,
    a.total_employees,
    a.employees_left,
    a.attrition_rate,
    (
        SELECT COUNT(*) + 1
        FROM (
            SELECT
                JobRole,
                ROUND(
                    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)
                    * 100.0 / COUNT(*),
                    2
                ) AS attrition_rate
            FROM employees
            GROUP BY JobRole
        ) AS b
        WHERE b.attrition_rate > a.attrition_rate
    ) AS attrition_rank
FROM (
    SELECT
        JobRole,
        COUNT(*) AS total_employees,
        SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
        ROUND(
            SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0
            / COUNT(*),
            2
        ) AS attrition_rate
    FROM employees
    GROUP BY JobRole
) AS a
ORDER BY attrition_rank;


-- ============================================================
-- 9. ATTRITION BY OVERTIME STATUS WITHIN EACH JOB ROLE
-- Concepts: multi-column GROUP BY, conditional aggregation
-- ============================================================

SELECT
    JobRole,
    OverTime,
    COUNT(*) AS total_employees,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
    ROUND(
        SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0
        / COUNT(*),
        2
    ) AS attrition_rate
FROM employees
GROUP BY JobRole, OverTime
ORDER BY JobRole, attrition_rate DESC;


/*
PROJECT FINDINGS RECORDED DURING ANALYSIS
(Results are based on the user's query outputs.)

- Overall attrition: 237 of 1,470 employees; 16.12%.
- Department attrition:
    Sales: 92 of 446; 20.63%.
    Human Resources: 12 of 63; 19.05%.
    Research & Development: 133 of 961; 13.84%.
- Overtime attrition overall:
    Overtime Yes: 127 of 416; 30.53%.
    Overtime No: 110 of 1,054; 10.44%.
- Highest attrition by job-role rate:
    Sales Representative: 39.76%.
    Laboratory Technician: 23.94%.
    Human Resources: 23.08%.
- Highest age-group attrition: Below 25; 39.18%.
- Highest tenure-group attrition: Less than 2 years; 34.88%.

Interpret these as descriptive findings from a sample dataset. They do not
establish that age, tenure, overtime, salary, or job role causes attrition.
*/
