
CREATE TABLE hr_employees (
    Age INT,
    Attrition VARCHAR(10),
    BusinessTravel VARCHAR(30),
    DailyRate INT,
    Department VARCHAR(50),
    DistanceFromHome INT,
    Education INT,
    EducationField VARCHAR(30),
    EmployeeCount INT,
    EmployeeNumber INT PRIMARY KEY,
    EnvironmentSatisfaction INT,
    Gender VARCHAR(10),
    HourlyRate INT,
    JobInvolvement INT,
    JobLevel INT,
    JobRole VARCHAR(50),
    JobSatisfaction INT,
    MaritalStatus VARCHAR(20),
    MonthlyIncome INT,
    MonthlyRate INT,
    NumCompaniesWorked INT,
    Over18 VARCHAR(5),
    OverTime VARCHAR(5),
    PercentSalaryHike INT,
    PerformanceRating INT,
    RelationshipSatisfaction INT,
    StandardHours INT,
    StockOptionLevel INT,
    TotalWorkingYears INT,
    TrainingTimesLastYear INT,
    WorkLifeBalance INT,
    YearsAtCompany INT,
    YearsInCurrentRole INT,
    YearsSinceLastPromotion INT,
    YearsWithCurrManager INT
);

select count(*) as total_rows from hr_employees;

-- DATA QUALITY CHECK 1: Duplicate Verification
-- Purpose: Ensure that 'EmployyNumber' serves as a strict Primary Key with zero duplicates.
-- Expected Result: An emply result set confirms complete data uniqueness across all employee records.
select EmployeeNumber, count(*) as duplicat_count
from hr_employees
group by EmployeeNumber
having count(*) > 1;

-- DATA QUALITY CHECK 2: Identifying Redundant/Constant Columns
-- Purpose: Check if 'EmployeeCount', 'Over18', and 'StandardHours' contain only unique value.
-- Expected Result: Acount of 1 for all columns indicates they provide no analytical value and should be excluded in Power BI to optimize memory.
select
count(distinct EmployeeCount) as unique_emp_count,
count(distinct Over18) as unique_over18,
count(distinct StandardHours) as unique_standard_hours
from hr_employees;

-- DATA QUALITY CHECK 3: Baseline Target Variable Distribution
-- Purpose: Explores the unique values and formatting of the primary KPI ('Attrition') and calculates the company's baseline turnover rate.
-- Expected Result: Displays the exact count and percentage split between active ('No') and departed ('Yes') employees.
select Attrition,
count(*) as numar_angajati,
round(count(*)*100.0/1470, 2) as procentaj
from hr_employees
group by Attrition;

-- BUSINESS METRICS & KPI EXPLORATION
-- 1. Main HR KPI Dashboard Summary
-- Calculates total talent pool, active workforce, baseline attribution, and employee averages.
select count(*) as total_employees,
sum(case when Attrition = 'No' then 1 else 0 end) as active_employees,
sum(case when Attrition = 'Yes' then 1 else 0 end) as departed_employees,
round(sum(case when Attrition = 'Yes' then 1 else 0 end) * 100.0/count(*), 2) as department_attrition_rate,
round(avg(Age), 1) as average_age,
round(avg(MonthlyIncome), 0) as average_monthly_salary,
round(avg(YearsAtCompany), 1) as average_years_at_company
from hr_employees;

-- 2. Attrition Breakdown by Key Dimention
-- Identifies employee segments with the highest turnover rates across demographics and job roles.

-- Attrition by Department
select Department,
count(*) as total_workforce,
sum(case when Attrition = 'Yes' then 1 else 0 end) as attrition_count,
round(sum(case when Attrition = 'Yes' then 1 else 0 end)*100.0/count(*), 2) as department_attrition_rate
from hr_employees
group by Department
order by department_attrition_rate desc;

-- Attrition by Overtime Work
select OverTime,
count(*) as total_workforce,
sum(case when Attrition = 'Yes' then 1 else 0 end) as attrition_count,
round(sum(case when Attrition = 'Yes' then 1 else 0 end)*100.0/count(*), 2) as overtime_attrition_rate
from hr_employees
group by OverTime;

-- Attrition by Job Role
select JobRole,
count(*) as total_workforce,
sum(case when Attrition = 'Yes' then 1 else 0 end) as attrition_count,
round(sum(case when Attrition = 'Yes' then 1 else 0 end)*100.0/count(*), 2) as role_attrition_rate
from hr_employees
group by JobRole
order by role_attrition_rate desc;
