
-- Q1. How many employees are there in the organization?

SELECT
    COUNT(*) AS Total_Employees
FROM Employee_Attrition;


-- Q2. How many employees stayed and how many left the organization?

SELECT
    CASE
        WHEN Attrition = 1 THEN 'Left'
        WHEN Attrition = 0 THEN 'Stayed'
    END AS Employee_Status,
    COUNT(*) AS Total_Employees
FROM Employee_Attrition
GROUP BY Attrition
ORDER BY Attrition;


-- Q3. What is the overall employee attrition rate?

SELECT
    ROUND(
        SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS Attrition_Rate_Percentage
FROM Employee_Attrition;


-- Q4. How many employees work in each department?

SELECT
    Department,
    COUNT(*) AS Total_Employees
FROM Employee_Attrition
GROUP BY Department
ORDER BY Total_Employees DESC;


-- Q5. What is the gender distribution of employees?

SELECT
    Gender,
    COUNT(*) AS Total_Employees,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM Employee_Attrition), 2
    ) AS Gender_Percentage
FROM Employee_Attrition
GROUP BY Gender;


-- Q6. What is the average monthly income of employees?

SELECT
    ROUND(AVG(MonthlyIncome), 2) AS Average_Monthly_Income
FROM Employee_Attrition;


-- Q7. Which department has the highest employee attrition rate?

SELECT
    Department,
    SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END)
        AS Employees_Left,
    ROUND(
        SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS Attrition_Rate
FROM Employee_Attrition
GROUP BY Department
ORDER BY Attrition_Rate DESC
LIMIT 1;


-- Q8. Which job role experiences the highest employee attrition rate?

SELECT
    JobRole,
    SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END)
        AS Employees_Left,
    ROUND(
        SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS Attrition_Rate
FROM Employee_Attrition
GROUP BY JobRole
ORDER BY Attrition_Rate DESC
LIMIT 1;


-- Q9. Does working overtime increase employee attrition?

SELECT
    OverTime,
    COUNT(*) AS Total_Employees,
    SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END)
        AS Employees_Left,
    ROUND(
        SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS Attrition_Rate
FROM Employee_Attrition
GROUP BY OverTime
ORDER BY Attrition_Rate DESC;


-- Q10. Does monthly income differ between employees who stayed and left?

SELECT
    CASE
        WHEN Attrition = 1 THEN 'Left'
        ELSE 'Stayed'
    END AS Employee_Status,
    COUNT(*) AS Total_Employees,
    ROUND(AVG(MonthlyIncome), 2) AS Average_Monthly_Income
FROM Employee_Attrition
GROUP BY Attrition;


-- Q11. Which age groups experience the highest employee attrition?

WITH AgeGroups AS
(
    SELECT
        Age,
        Attrition,
        CASE
            WHEN Age BETWEEN 18 AND 25 THEN '18-25'
            WHEN Age BETWEEN 26 AND 35 THEN '26-35'
            WHEN Age BETWEEN 36 AND 45 THEN '36-45'
            WHEN Age BETWEEN 46 AND 55 THEN '46-55'
            ELSE '56+'
        END AS Age_Group
    FROM Employee_Attrition
)
SELECT
    Age_Group,
    COUNT(*) AS Total_Employees,
    SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END)
        AS Employees_Left,
    ROUND(
        SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS Attrition_Rate
FROM AgeGroups
GROUP BY Age_Group
ORDER BY Attrition_Rate DESC;


-- Q12. Does job satisfaction influence employee attrition?

SELECT
    JobSatisfaction,
    COUNT(*) AS Total_Employees,
    SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END)
        AS Employees_Left,
    ROUND(
        SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS Attrition_Rate
FROM Employee_Attrition
GROUP BY JobSatisfaction
ORDER BY Attrition_Rate DESC;


-- Q13. Rank employees by monthly income within each department.

SELECT
    EmployeeNumber,
    Department,
    JobRole,
    Age,
    MonthlyIncome,
    RANK() OVER (
        PARTITION BY Department
        ORDER BY MonthlyIncome DESC
    ) AS Income_Rank
FROM Employee_Attrition
ORDER BY Department, Income_Rank;


-- Q14. Find the Top 3 highest-paid employees in each department.

WITH RankedEmployees AS
(
    SELECT
        EmployeeNumber,
        Department,
        JobRole,
        Age,
        MonthlyIncome,
        ROW_NUMBER() OVER (
            PARTITION BY Department
            ORDER BY MonthlyIncome DESC, EmployeeNumber
        ) AS Income_Rank
    FROM Employee_Attrition
)
SELECT *
FROM RankedEmployees
WHERE Income_Rank <= 3
ORDER BY Department, Income_Rank;


-- Q15. Which employees earn more than their department's average salary?

SELECT
    EmployeeNumber,
    Department,
    JobRole,
    Age,
    MonthlyIncome,
    Avg_Department_Salary
FROM
(
    SELECT
        EmployeeNumber,
        Department,
        JobRole,
        Age,
        MonthlyIncome,
        AVG(MonthlyIncome)
            OVER (PARTITION BY Department)
            AS Avg_Department_Salary
    FROM Employee_Attrition
) AS x
WHERE MonthlyIncome > Avg_Department_Salary
ORDER BY Department, MonthlyIncome DESC;


-- Q16. Calculate the average monthly income for each job level.

SELECT
    JobLevel,
    COUNT(*) AS Total_Employees,
    ROUND(AVG(MonthlyIncome), 2) AS Avg_JobLevel_Income
FROM Employee_Attrition
GROUP BY JobLevel
ORDER BY JobLevel;


-- Q17. Which departments have an attrition rate above the company average?

WITH DepartmentAttrition AS
(
    SELECT
        Department,
        COUNT(*) AS Total_Employees,
        SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END)
            AS Employees_Left,
        ROUND(
            SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END)
            * 100.0 / COUNT(*), 2
        ) AS Attrition_Rate
    FROM Employee_Attrition
    GROUP BY Department
),
CompanyAttrition AS
(
    SELECT
        ROUND(
            SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END)
            * 100.0 / COUNT(*), 2
        ) AS Company_Attrition_Rate
    FROM Employee_Attrition
)
SELECT
    d.Department,
    d.Total_Employees,
    d.Employees_Left,
    d.Attrition_Rate,
    c.Company_Attrition_Rate
FROM DepartmentAttrition d
CROSS JOIN CompanyAttrition c
WHERE d.Attrition_Rate > c.Company_Attrition_Rate
ORDER BY d.Attrition_Rate DESC;


-- Q18. Categorize employees into experience levels using CASE.

SELECT
    EmployeeNumber,
    Department,
    JobRole,
    Age,
    TotalWorkingYears,
    CASE
        WHEN TotalWorkingYears <= 2 THEN 'Fresher'
        WHEN TotalWorkingYears BETWEEN 3 AND 5 THEN 'Junior'
        WHEN TotalWorkingYears BETWEEN 6 AND 10 THEN 'Mid-Level'
        WHEN TotalWorkingYears BETWEEN 11 AND 20 THEN 'Senior'
        ELSE 'Expert'
    END AS Experience_Level
FROM Employee_Attrition
ORDER BY TotalWorkingYears;


-- Q19. Find employees with the longest tenure in each department.

WITH DepartmentTenure AS
(
    SELECT
        EmployeeNumber,
        Department,
        JobRole,
        Age,
        YearsAtCompany,
        RANK() OVER (
            PARTITION BY Department
            ORDER BY YearsAtCompany DESC
        ) AS Tenure_Rank
    FROM Employee_Attrition
)
SELECT *
FROM DepartmentTenure
WHERE Tenure_Rank = 1
ORDER BY Department;


-- Q20. Create an HR Summary Report showing employee count,
-- attrition rate, and average salary by department.

SELECT
    Department,
    COUNT(*) AS Total_Employees,

    SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END)
        AS Employees_Left,

    SUM(CASE WHEN Attrition = 0 THEN 1 ELSE 0 END)
        AS Employees_Stayed,

    ROUND(
        SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS Attrition_Rate,

    ROUND(AVG(MonthlyIncome), 2) AS Average_Salary

FROM Employee_Attrition
GROUP BY Department
ORDER BY Attrition_Rate DESC;


-- =========================================================
-- END OF HR EMPLOYEE ATTRITION ANALYSIS
-- =========================================================
