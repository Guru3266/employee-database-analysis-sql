# Employee Database Analysis using SQL

A normalized two-table employee management database with a full query library covering filtering, joins, grouping, and aggregation — built and validated against 77 sample employee records across 8 departments.

## 📂 Files

| File | Description |
|---|---|
| `schema.sql` | Table definitions (`Departments`, `Employees`) with primary/foreign keys, constraints, and indexes |
| `seed_data.sql` | Sample data — 8 departments, 77 employees (incl. 2 unassigned, to demonstrate NULL/LEFT JOIN handling) |
| `queries.sql` | 17 queries organized by skill: SELECT/WHERE, aggregates, GROUP BY, JOINs, and combined advanced queries |

> All queries were executed end-to-end against the schema + seed data with **zero errors** before being committed (validated with SQLite 3.45; written in portable ANSI SQL — see *Compatibility* below).

## 🗂 Schema

```
Departments                    Employees
┌─────────────────┐            ┌──────────────────┐
│ Department_ID PK │───┐        │ Employee_ID    PK │
│ Department_Name  │   └───────<│ Department_ID  FK │
└─────────────────┘            │ Name              │
                                │ Job_Title         │
                                │ Salary            │
                                │ Hire_Date         │
                                └──────────────────┘
```

`Employees.Department_ID` is **nullable** on purpose — two sample employees are unassigned trainees, which lets `queries.sql` demonstrate `LEFT JOIN` / `IS NULL` patterns that come up constantly in real HR data.

## 🛠 Skills Demonstrated

- **SELECT / WHERE** — filtering by salary threshold, hire date range, NULL checks
- **Aggregate Functions** — `MAX`, `MIN`, `AVG`, `SUM`, `COUNT`
- **GROUP BY** (+ `HAVING`) — average salary by department, headcount by department, payroll for departments above a size threshold
- **JOINS** — `INNER JOIN`, `LEFT JOIN`, correlated subquery joins
- **Advanced combos** — highest earner per department (subquery *and* window-function versions), employees paid above their department's average, top 5 company-wide earners, salary range per department

## 📊 Key Results

| Question | Answer |
|---|---|
| Highest salary company-wide | **$187,400** (Engineering Manager) |
| Total employees | **77** |
| Top-paying department (avg) | **Engineering** — $128,693.75 avg |
| Largest department | **Engineering** — 16 employees |

**Average salary by department:**

| Department | Avg Salary |
|---|---|
| Engineering | $128,693.75 |
| IT | $92,150.00 |
| Sales | $90,700.00 |
| Human Resources | $81,333.33 |
| Marketing | $76,900.00 |
| Finance | $76,375.00 |
| Operations | $69,900.00 |
| Customer Support | $61,033.33 |

## ✅ How to Run

**SQLite (no install needed beyond the CLI):**
```bash
sqlite3 employees.db < schema.sql
sqlite3 employees.db < seed_data.sql
sqlite3 employees.db < queries.sql
```

**MySQL / PostgreSQL:**
Run the three files in the same order through your client of choice (`mysql -u user -p db < schema.sql`, or paste into pgAdmin / DBeaver / MySQL Workbench). The schema uses standard types (`INTEGER`, `VARCHAR`, `DECIMAL`, `DATE`) that work as-is on both engines.

### Compatibility notes
- Query 5.1 (highest earner per department) is written twice: a **subquery version** that works on every SQL engine, and a **window-function (`RANK() OVER`) version** for engines that support it (MySQL 8.0+, PostgreSQL, SQL Server, SQLite 3.25+).
- `DATE(..., '-2 years')` in query 1.2 is SQLite syntax — the MySQL equivalent is `DATE_SUB(..., INTERVAL 2 YEAR)`, and PostgreSQL's is `... - INTERVAL '2 years'`.

## 🧰 Tools

SQL (SQLite / MySQL / PostgreSQL compatible)
