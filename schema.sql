-- ============================================================
-- Employee Management Analysis — Schema
-- ============================================================
-- Standard ANSI SQL, tested on SQLite; fully compatible with
-- MySQL / PostgreSQL with minor type adjustments (see README).
-- ============================================================

DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Departments;

CREATE TABLE Departments (
    Department_ID   INTEGER PRIMARY KEY,
    Department_Name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Employees (
    Employee_ID   INTEGER PRIMARY KEY,
    Name          VARCHAR(100) NOT NULL,
    Department_ID INTEGER,                  -- FK, nullable (unassigned employees, e.g. new trainees)
    Job_Title     VARCHAR(60) NOT NULL,
    Salary        DECIMAL(10,2) NOT NULL CHECK (Salary > 0),
    Hire_Date     DATE NOT NULL,
    FOREIGN KEY (Department_ID) REFERENCES Departments(Department_ID)
);

-- Helpful indexes for the JOIN / GROUP BY / WHERE patterns used in queries.sql
CREATE INDEX idx_employees_department ON Employees(Department_ID);
CREATE INDEX idx_employees_salary ON Employees(Salary);
