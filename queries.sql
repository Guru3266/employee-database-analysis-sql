-- ============================================================
-- Employee Management Analysis — Analysis Queries
-- ============================================================
-- Organized by skill. Run after schema.sql and seed_data.sql.
-- ============================================================


-- ----------------------------------------------------------
-- 1. SELECT + WHERE
-- ----------------------------------------------------------

-- 1.1 All employees earning more than 100,000
SELECT Employee_ID, Name, Job_Title, Salary
FROM Employees
WHERE Salary > 100000
ORDER BY Salary DESC;

-- 1.2 Employees hired in the last 2 years (relative to most recent hire in the table)
SELECT Name, Job_Title, Hire_Date
FROM Employees
WHERE Hire_Date >= DATE((SELECT MAX(Hire_Date) FROM Employees), '-2 years')
ORDER BY Hire_Date DESC;

-- 1.3 Employees with no department assigned (NULL handling)
SELECT Employee_ID, Name, Job_Title
FROM Employees
WHERE Department_ID IS NULL;


-- ----------------------------------------------------------
-- 2. AGGREGATE FUNCTIONS
-- ----------------------------------------------------------

-- 2.1 Highest salary in the company
SELECT MAX(Salary) AS Highest_Salary
FROM Employees;

-- 2.2 Lowest, average, and total salary across the company
SELECT
    MIN(Salary)            AS Lowest_Salary,
    ROUND(AVG(Salary), 2)  AS Average_Salary,
    SUM(Salary)            AS Total_Payroll,
    COUNT(*)                AS Employee_Count
FROM Employees;

-- 2.3 Total number of employees
SELECT COUNT(*) AS Employee_Count
FROM Employees;


-- ----------------------------------------------------------
-- 3. GROUP BY
-- ----------------------------------------------------------

-- 3.1 Average salary by department
SELECT
    d.Department_Name,
    ROUND(AVG(e.Salary), 2) AS Avg_Salary
FROM Employees e
JOIN Departments d ON e.Department_ID = d.Department_ID
GROUP BY d.Department_Name
ORDER BY Avg_Salary DESC;

-- 3.2 Employee count by department
SELECT
    d.Department_Name,
    COUNT(e.Employee_ID) AS Employee_Count
FROM Departments d
LEFT JOIN Employees e ON d.Department_ID = e.Department_ID
GROUP BY d.Department_Name
ORDER BY Employee_Count DESC;

-- 3.3 Department headcount AND payroll, only for departments with more than 5 employees
SELECT
    d.Department_Name,
    COUNT(e.Employee_ID)     AS Employee_Count,
    SUM(e.Salary)            AS Total_Payroll,
    ROUND(AVG(e.Salary), 2)  AS Avg_Salary
FROM Employees e
JOIN Departments d ON e.Department_ID = d.Department_ID
GROUP BY d.Department_Name
HAVING COUNT(e.Employee_ID) > 5
ORDER BY Total_Payroll DESC;


-- ----------------------------------------------------------
-- 4. JOINS
-- ----------------------------------------------------------

-- 4.1 INNER JOIN — every employee with their department name
SELECT
    e.Employee_ID,
    e.Name,
    e.Job_Title,
    d.Department_Name,
    e.Salary
FROM Employees e
INNER JOIN Departments d ON e.Department_ID = d.Department_ID
ORDER BY d.Department_Name, e.Salary DESC;

-- 4.2 LEFT JOIN — include employees even if their department is unassigned (NULL)
SELECT
    e.Employee_ID,
    e.Name,
    COALESCE(d.Department_Name, 'Unassigned') AS Department_Name
FROM Employees e
LEFT JOIN Departments d ON e.Department_ID = d.Department_ID
ORDER BY Department_Name;

-- 4.3 LEFT JOIN — departments that currently have zero employees (none in this dataset,
--     but the query is written to surface any in the future)
SELECT d.Department_Name
FROM Departments d
LEFT JOIN Employees e ON d.Department_ID = e.Department_ID
WHERE e.Employee_ID IS NULL;


-- ----------------------------------------------------------
-- 5. COMBINED / ADVANCED — JOIN + GROUP BY + WHERE + aggregates together
-- ----------------------------------------------------------

-- 5.1 Highest-paid employee in EACH department (portable subquery version —
--     works on SQLite, MySQL 5.7+, PostgreSQL, SQL Server)
SELECT
    d.Department_Name,
    e.Name,
    e.Job_Title,
    e.Salary
FROM Employees e
JOIN Departments d ON e.Department_ID = d.Department_ID
WHERE e.Salary = (
    SELECT MAX(e2.Salary)
    FROM Employees e2
    WHERE e2.Department_ID = e.Department_ID
)
ORDER BY e.Salary DESC;

-- 5.2 Highest-paid employee in EACH department — window-function version
--     (cleaner syntax; requires MySQL 8.0+, PostgreSQL, SQL Server, or SQLite 3.25+)
SELECT Department_Name, Name, Job_Title, Salary
FROM (
    SELECT
        d.Department_Name,
        e.Name,
        e.Job_Title,
        e.Salary,
        RANK() OVER (PARTITION BY e.Department_ID ORDER BY e.Salary DESC) AS Salary_Rank
    FROM Employees e
    JOIN Departments d ON e.Department_ID = d.Department_ID
) ranked
WHERE Salary_Rank = 1
ORDER BY Salary DESC;

-- 5.3 Employees earning above their own department's average salary
SELECT
    d.Department_Name,
    e.Name,
    e.Salary,
    dept_avg.Avg_Salary
FROM Employees e
JOIN Departments d ON e.Department_ID = d.Department_ID
JOIN (
    SELECT Department_ID, AVG(Salary) AS Avg_Salary
    FROM Employees
    GROUP BY Department_ID
) dept_avg ON e.Department_ID = dept_avg.Department_ID
WHERE e.Salary > dept_avg.Avg_Salary
ORDER BY d.Department_Name, e.Salary DESC;

-- 5.4 Top 5 highest-paid employees company-wide, with their department
SELECT
    e.Name,
    d.Department_Name,
    e.Job_Title,
    e.Salary
FROM Employees e
JOIN Departments d ON e.Department_ID = d.Department_ID
ORDER BY e.Salary DESC
LIMIT 5;

-- 5.5 Department salary range (max - min) — identifies most/least pay disparity
SELECT
    d.Department_Name,
    MIN(e.Salary) AS Min_Salary,
    MAX(e.Salary) AS Max_Salary,
    MAX(e.Salary) - MIN(e.Salary) AS Salary_Range
FROM Employees e
JOIN Departments d ON e.Department_ID = d.Department_ID
GROUP BY d.Department_Name
ORDER BY Salary_Range DESC;
