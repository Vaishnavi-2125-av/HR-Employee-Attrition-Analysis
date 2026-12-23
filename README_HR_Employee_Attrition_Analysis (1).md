# HR Employee Attrition Analysis using SQL

## Project Overview

This project analyses employee attrition using SQL to identify patterns across departments, job roles, age groups, years at the company, salary levels, and overtime status.

The goal is to turn employee data into clear descriptive insights that can help HR teams decide where to investigate retention challenges.

**Database:** MySQL  
**SQL environment:** MySQL Workbench  
**Database name:** `hr_analytics`  
**Table name:** `employees`  
**Dataset size:** 1,470 employee records

## Business Questions

1. What percentage of employees left the organization?
2. Which job roles have the highest number of employees leaving?
3. Which employees who left earned below the overall average income?
4. How does attrition vary by years at the company?
5. Which age groups have the highest attrition?
6. Which job roles have the highest attrition rates?
7. Which departments have attrition above the company average?
8. How can job roles be ranked by attrition rate?
9. Is overtime associated with higher attrition within job roles?

## Dataset

The project uses the **IBM HR Analytics Employee Attrition & Performance** sample dataset, commonly distributed through Kaggle.

- Dataset source: [IBM HR Analytics Employee Attrition & Performance – Kaggle](https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset)
- Records: 1,470
- Attributes: 35
- Target field: `Attrition` (`Yes` / `No`)

**Data note:** This is a synthetic/sample HR dataset. The analysis should not be described as an audit of IBM's actual workforce or confidential employee records. Check the dataset page for its current usage and licensing terms before redistribution.

## Tools and Technologies

- MySQL
- MySQL Workbench
- SQL

## SQL Concepts Demonstrated

- `SELECT`, `WHERE`, `ORDER BY`, `LIMIT`
- Aggregate functions: `COUNT()`, `SUM()`, `AVG()`, `MIN()`, `MAX()`
- `GROUP BY`
- Conditional aggregation using `CASE WHEN`
- Calculated metrics and percentage calculations
- Scalar subqueries
- Correlated subqueries
- Derived tables
- Common Table Expressions (CTEs)
- `CROSS JOIN`
- Multi-column grouping

## Project Structure

```text
HR-Employee-Attrition-Analysis/
├── HR_Employee_Attrition_Analysis.sql
├── README.md
└── screenshots/
    ├── 01_overall_attrition.png
    ├── 02_department_attrition.png
    ├── 03_job_role_attrition.png
    ├── 04_experience_attrition.png
    ├── 05_age_group_attrition.png
    └── 06_overtime_by_job_role.png
```

## Key Findings

The following findings are based on the SQL query outputs produced during this project.

### 1. Overall Attrition

- Employees who left: **237**
- Total employees: **1,470**
- Overall attrition rate: **16.12%**

### 2. Department Attrition

| Department | Total employees | Employees left | Attrition rate |
|---|---:|---:|---:|
| Sales | 446 | 92 | 20.63% |
| Human Resources | 63 | 12 | 19.05% |
| Research & Development | 961 | 133 | 13.84% |

Sales and Human Resources had attrition rates above the overall company rate of 16.12%.

### 3. Attrition by Years at Company

| Experience group | Total employees | Employees left | Attrition rate |
|---|---:|---:|---:|
| Less than 2 years | 215 | 75 | 34.88% |
| 2–5 years | 561 | 87 | 15.51% |
| 6–10 years | 448 | 55 | 12.28% |
| Above 10 years | 246 | 20 | 8.13% |

The less-than-two-years group had the highest attrition rate.

### 4. Attrition by Age Group

| Age group | Total employees | Employees left | Attrition rate |
|---|---:|---:|---:|
| Below 25 | 97 | 38 | 39.18% |
| 25–34 | 554 | 112 | 20.22% |
| 35–44 | 505 | 51 | 10.10% |
| 45–54 | 245 | 25 | 10.20% |
| 55 and above | 69 | 11 | 15.94% |

Employees below 25 had the highest attrition rate in this sample.

### 5. Attrition by Job Role

| Job role | Total employees | Employees left | Attrition rate |
|---|---:|---:|---:|
| Sales Representative | 83 | 33 | 39.76% |
| Laboratory Technician | 259 | 62 | 23.94% |
| Human Resources | 52 | 12 | 23.08% |
| Sales Executive | 326 | 57 | 17.48% |
| Research Scientist | 292 | 47 | 16.10% |
| Manufacturing Director | 145 | 10 | 6.90% |
| Healthcare Representative | 131 | 9 | 6.87% |
| Manager | 102 | 5 | 4.90% |
| Research Director | 80 | 2 | 2.50% |

Sales Representatives had the highest job-role attrition rate.

### 6. Overtime and Attrition

Overall overtime comparison:

| Overtime | Total employees | Employees left | Attrition rate |
|---|---:|---:|---:|
| Yes | 416 | 127 | 30.53% |
| No | 1,054 | 110 | 10.44% |

Within job roles, overtime attrition was particularly high for:
- Sales Representatives: 66.67% with overtime vs 28.81% without overtime.
- Laboratory Technicians: 50.00% vs 15.74%.
- Research Scientists: 34.02% vs 7.18%.

Healthcare Representatives were an exception: 5.41% with overtime vs 7.45% without overtime.

## Business Recommendations

Based on these descriptive patterns, an HR team could investigate:

1. **Early-tenure retention:** Review onboarding, manager support, mentoring, training and career clarity for employees in their first two years.
2. **Sales Representative retention:** Examine sales targets, incentive structures, workload, manager support and career progression.
3. **Overtime workload:** Review staffing and overtime distribution, especially for Sales Representatives and Laboratory Technicians.
4. **Department-level trends:** Explore the reasons behind higher attrition in Sales and Human Resources.
5. **Further analysis:** Compare attrition with job satisfaction, work-life balance, business travel, compensation and promotion history before making policy decisions.

These are investigation priorities, not proven causes of attrition.

## How to Run the Project

1. Download the dataset from the source listed above.
2. Open MySQL Workbench and create a database:

   ```sql
   CREATE DATABASE hr_analytics;
   USE hr_analytics;
   ```

3. Import the CSV into a table named `employees`.
4. Check the imported structure:

   ```sql
   DESCRIBE employees;
   SELECT COUNT(*) FROM employees;
   ```

5. Confirm the age column is named `Age`. If it imported with a BOM-prefixed name such as `ï»¿Age`, rename it:

   ```sql
   ALTER TABLE employees
   RENAME COLUMN `ï»¿Age` TO Age;
   ```

   Run the rename only if that is the exact column name shown by `DESCRIBE`.

6. Open `HR_Employee_Attrition_Analysis.sql` in MySQL Workbench.
7. Select the `hr_analytics` schema and execute the numbered queries individually.

**Compatibility note:** The CTE query requires MySQL 8.0 or later. The ranking query uses a correlated subquery rather than a window function.

## Limitations

- The dataset is a sample/synthetic dataset and may not represent a real organization's workforce.
- The analysis is descriptive and does not establish causation.
- Some age and experience bands were created for this analysis.
- Salary bands, where used in exploratory analysis, are analyst-defined categories; the dataset's income values should not automatically be interpreted as a particular currency.
- Small groups can produce volatile percentages. Interpret rates alongside group sizes.
- Additional statistical testing and validation would be required before making real HR policy decisions.

## Skills Demonstrated

SQL querying | Data cleaning checks | Exploratory data analysis | Aggregation | Subqueries | CTEs | Business insights | Analytical problem-solving

## Author

**Vaishnavi Galagali**  
Aspiring Data Analyst
