/* Module 07: queries */

USE [db_NameSurname];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF DB_NAME() <> N'db_NameSurname'
    THROW 50002, N'Wrong database context. Expected db_NameSurname.', 1;
GO

SELECT * FROM [dbo].[tbl_Lookups];
SELECT * FROM [dbo].[tbl_Departments];
SELECT * FROM [dbo].[tbl_Employees];
SELECT * FROM [dbo].[tbl_Wages];
SELECT * FROM [dbo].[tbl_Users];

/* Payroll */
SELECT e.[Empl_Name], l.[Month], w.[Wage_Date], w.[Wage_Amount], w.[Wage_Commission], w.[Wage_Total], w.[Wage_Year]
FROM [dbo].[tbl_Wages] AS w
JOIN [dbo].[tbl_Employees] AS e ON e.[Empl_ID] = w.[Empl_ID]
JOIN [dbo].[tbl_Lookups] AS l ON l.[LK_ID] = w.[Month_ID]
ORDER BY e.[Empl_Name], w.[Month_ID];

/* Totals by department */
SELECT d.[Dept_Name], COUNT(*) AS [Payment_Count], SUM(w.[Wage_Total]) AS [Total_Paid]
FROM [dbo].[tbl_Wages] AS w
JOIN [dbo].[tbl_Employees] AS e ON e.[Empl_ID] = w.[Empl_ID]
JOIN [dbo].[tbl_Departments] AS d ON d.[Dept_ID] = e.[Dept_ID]
GROUP BY d.[Dept_Name]
ORDER BY [Total_Paid] DESC;

/* Department managers */
SELECT d.[Dept_Name], e.[Empl_Name] AS [Manager]
FROM [dbo].[tbl_Departments] AS d
LEFT JOIN [dbo].[tbl_Employees] AS e ON e.[Empl_ID] = d.[Manager_ID];

/* Lookup rows with an empty category (V21-V25): no rows expected */
SELECT e.[Empl_ID], e.[Gender_ID] FROM [dbo].[tbl_Employees] AS e
JOIN [dbo].[tbl_Lookups] AS l ON l.[LK_ID] = e.[Gender_ID] WHERE l.[Gender] IS NULL;
SELECT e.[Empl_ID], e.[Title_ID] FROM [dbo].[tbl_Employees] AS e
JOIN [dbo].[tbl_Lookups] AS l ON l.[LK_ID] = e.[Title_ID] WHERE l.[Title] IS NULL;
SELECT u.[User_ID], u.[Role_ID] FROM [dbo].[tbl_Users] AS u
JOIN [dbo].[tbl_Lookups] AS l ON l.[LK_ID] = u.[Role_ID] WHERE l.[Role] IS NULL;
SELECT w.[Wage_ID], w.[Month_ID] FROM [dbo].[tbl_Wages] AS w
JOIN [dbo].[tbl_Lookups] AS l ON l.[LK_ID] = w.[Month_ID] WHERE l.[Month] IS NULL;
GO
