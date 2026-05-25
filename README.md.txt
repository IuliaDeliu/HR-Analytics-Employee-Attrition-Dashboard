# End-to-End HR Analytics: Employy Retention & Attrition Interactive Dashboard

## Project Overview & Objective
The primary objective of this project is to solve a critical corporate challenge: 
**Why are employees leaving the organization, and what actionable risk patterns can we identify to drive data-backed retention strategies?**

This project demonstrates a comprehensive, professional data analytics lifecycle. 
It bridges data auditing in MySQL, advanced dimensional modeling (Star Schema) via Power Query, 
and executive-level visual storytelling using customized Power BI dashboards.

---

## Tech Stack & Skills Demonstrated
*  Database Management: MySQL (Data Auditing, Integrity & Quality Verification Queries).
*  ETL & Transformation: Power Query (Staging data handling, column/row pruning, custom data type mapping).
*  Data Architecture: Enterprise-level Star Schema Design (Separation of Fact and Dimension tables).
*  Analytical Engineering: Pure DAX (Data Analysis Expressions) for standalone, cross-filtered corporate KPIs.
*  UI/UX & Data Storytelling: Clean layout design, monochromatic category formatting, and risk-targeted color alerts (Conditional Heatmaps).

---

## Data Architecture: Star Schema Model
To prevent data redundancy and simulate real enterprise data warehousing behavior, 
the flat raw dataset was restructured from a single sheet into a high-performance Star Schema model inside Power BI:

*  `Fact_HR` (Central Fact Table): Holds core measurable, numeric transactional data (`MonthlyIncome`, `Attrition`, satisfaction survey scores, operational metrics) connected via specific relational keys.
*  `Dim_Employee` (Dimension Table): Isolate stable personal and demographic employee profiles linked via `EmployeeNumber` (1-to-1 relationship with the fact table for deep slicing). Contains `Age`, `Gender`, `MaritalStatus`, `Education`, and `EducationField`.
*  `Dim_Job` (Dimension Table): Centralizes workplace structural categories linked via a surrogate `JobKey` (1-to-Many relationship with the fact table). Contains `Department`, `JobRole`, and `JobLevel`.
*  `_All Measures` (Dedicated Calculation Repository): Created as a clean, calculation-only table to house pure analytical DAX metrics, separate from raw columns.

---

##  Technical Phase 1: SQL Data Audit & Quality Exploration
Before ingesting any data into the visualization engine, a rigorous data quality audit was conducted in MySQL Workbench to establish exact business baselines.

```sql
-- DATA QUALITY CHECK 1: Duplicate Verification
-- Purpose: Ensures that 'EmployeeNumber' serves as a strict Primary Key with zero duplicates.
SELECT EmployeeNumber, COUNT(*) AS duplicate_count
FROM hr_employees
GROUP BY EmployeeNumber
HAVING COUNT(*) > 1;

-- DATA QUALITY CHECK 2: Identifying Redundant/Constant Columns
-- Purpose: Excludes zero-variance metrics ('EmployeeCount', 'Over18', 'StandardHours') to optimize Power BI memory.
SELECT 
    COUNT(DISTINCT EmployeeCount) AS unique_emp_count,
    COUNT(DISTINCT Over18) AS unique_over18,
    COUNT(DISTINCT StandardHours) AS unique_standard_hours
FROM hr_employees;

-- BUSINESS METRICS EXPLORATION: Establish Global Corporate Baselines
SELECT 
    COUNT(*) AS total_employees,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS departed_employees,
    ROUND(SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate_percent,
    ROUND(AVG(MonthlyIncome), 0) AS average_monthly_salary
FROM hr_employees;
```

---

## Technical Phase 2: Core DAX Measures
Standalone measures were engineered to drive the dynamic summary cards across pages:
*   `Total Employees = COUNT(Fact_HR[EmployeeNumber])`
*   `Attrition Count = CALCULATE(COUNT(Fact_HR[EmployeeNumber]), Fact_HR[Attrition] = "Yes")`
*   `Attrition Rate = DIVIDE([Attrition Count], [Total Employees], 0)` (Formatted as `%`)
*   `Average Salary = AVERAGE(Fact_HR[MonthlyIncome])`

---

## 🔍 The Data Story: Key Business Insights Extracted

By combining the cross-filtering power of the Star Schema with specific visual cues, the dashboard exposes critical retention threats:

### 1. The Operational Danger Zone: Overtime Burnout
*   The company has a baseline turnover rate of 16.12% (237 departed employees out of 1,470 total). This is our corporate benchmark.
*   However, employees subjected to OverTime work face a staggering attrition rate of 30.53%, compared to just 10.44% for those who maintain a standard schedule. 
*   The Overtime Trigger: Overtime work is directly tied to 74.52% of all global departures in the company. When filtering the dashboard down to vulnerable sub-segments (such as Research & Development staff who are Single), the internal distribution shifts instantly to a 50/50 breakdown, highlighting how critical scheduling is to specific demographics.

### 2. Role-Specific Attrition Crises (Sales Representatives)
*   The Sales Department triggers the highest structural risk with a 20.63% turnover rate, exceeding the company benchmark.
*   Drilling down into specific job roles, Sales Representatives are in a catastrophic retention emergency with a 39.76% attrition rate. Nearly 4 out of every 10 Sales Representatives leave the organization.

### 3. Satisfaction vs. Attrition Correlation
*   The customized Conditional Formatting Matrix Heatmap immediately highlights that the departure volume is heavily concentrated among Laboratory Technicians (62 total departures) and Human Resources staff (12 total departures).
*   Crucially, these spikes are tightly grouped in Job Satisfaction levels 1 (Low) and 3 (Medium), flashing intense visual alerts for C-suite executives that immediate workflow interventions or compensation adjustment reviews are required for these exact roles.

---

## Dashboard UI/UX Architecture
*   Page 1: Executive Overview: Houses high-level clean corporate summary cards. Demographic age trends are smoothed out into actionable 5-year intervals using Data Bins for cleaner readability. The gender split is presented using a mature, monochromatic palette (Slate & Steel Grey) to prevent visual clutter and keep focus on the two highlighted Red-Alert Attrition Cards.
*   Page 2: Attrition Deep Dive: A dedicated operational risk dashboard. It uses a high-contrast theme where a single bold accent color (Crimson Red) is reserved exclusively for risk vectors (Turnover by Role, OverTime slice, and the satisfaction heatmap) to instantly guide executive attention to friction points.

