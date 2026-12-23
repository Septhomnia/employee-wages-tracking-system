/* Module 04: tbl_Wages. Run after 01_create_database.sql. */

USE [db_NameSurname];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF DB_NAME() <> N'db_NameSurname'
    THROW 50002, N'Wrong database context. Expected db_NameSurname.', 1;

CREATE TABLE [dbo].[tbl_Wages]
(
    [Wage_ID]         int IDENTITY(1,1) NOT NULL,
    [Empl_ID]         int               NOT NULL,
    [Wage_Date]       date              NOT NULL,
    [Wage_Amount]     decimal(12,2)     NOT NULL,
    [Wage_Commission] decimal(12,2)     NOT NULL
        CONSTRAINT [DF_tbl_Wages_Wage_Commission] DEFAULT (0),
    [Wage_Total]      AS ([Wage_Amount] + [Wage_Commission]),
    [Month_ID]        int               NOT NULL,
    [Wage_Year]       AS (DATEPART(year, [Wage_Date])),

    CONSTRAINT [PK_tbl_Wages] PRIMARY KEY CLUSTERED ([Wage_ID]),
    CONSTRAINT [CK_tbl_Wages_Amount] CHECK ([Wage_Amount] >= 0),
    CONSTRAINT [CK_tbl_Wages_Commission] CHECK ([Wage_Commission] >= 0),
    CONSTRAINT [CK_tbl_Wages_Month_ID] CHECK ([Month_ID] BETWEEN 1 AND 12)
);
GO
