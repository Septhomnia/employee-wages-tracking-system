# EWTA Database - QA Test Scenarios

| Test ID | Test Category | Target Table(s) | Test Description | Expected Result | Status |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **TC-01** | Schema Integrity | All 5 Tables | Verify that `tbl_Departments`, `tbl_Employees`, `tbl_Wages`, `tbl_Users`, and `tbl_Lookups` exist in the database. | Query returns all 5 tables (`[PASS]`). | Pending |
| **TC-02** | Computed Columns | `tbl_Employees`, `tbl_Wages` | Insert a valid employee and wage record; verify `Empl_Name`, `Wage_Total`, and `Wage_Year` are auto-calculated. | `Empl_Name = 'Ali Yilmaz'`, `Wage_Total = 55000.00`, `Wage_Year = 2026` (`[PASS]`). | Pending |
| **TC-03** | Unique Constraint | `tbl_Users` | Attempt to insert two users with the same `User_Name`. | SQL Server blocks the duplicate insert with Error 2627/2601 (`[PASS]`). | Pending |
| **TC-04** | Foreign Key Integrity | `tbl_Employees` -> `tbl_Departments` | Attempt to insert an employee referencing a non-existent `Dept_ID` (`999999`). | SQL Server rejects the insert with FK violation Error 547 (`[PASS]`). | Pending |
| **TC-05** | Foreign Key Integrity | `tbl_Wages` -> `tbl_Employees` | Attempt to insert a wage record referencing a non-existent `Empl_ID` (`999999`). | SQL Server rejects the insert with FK violation Error 547 (`[PASS]`). | Pending |
| **TC-06** | Referential Integrity (Delete) | `tbl_Employees`, `tbl_Wages` | Attempt to delete an employee who has existing linked records in `tbl_Wages`. | SQL Server blocks deletion to prevent orphan records (Error 547) (`[PASS]`). | Pending |
| **TC-07** | Check Constraint | `tbl_Wages` | Attempt to insert a negative `Wage_Amount` (`-5000.00`). | SQL Server rejects the record with CHECK violation Error 547 (`[PASS]`). | Pending |
| **TC-08** | Relational Query (JOIN) | All 5 Tables | Execute a multi-table JOIN across employees, departments, users, lookups, and wages. | Query executes cleanly without errors and returns expected row count (`[PASS]`). | Pending |