/* ============================================================================
   Employee Wages Tracking Application (EWTA)
   Module 02: Employees table

   Target:   Microsoft SQL Server 2025 Express
   Context:  Runs in [db_NameSurname], created by 01_create_database.sql.
   Order:    Run only after module 01 has succeeded.
   Keys:     Foreign keys for Dept_ID, Gender_ID, Title_ID and Entered_ID are
             created later by the foreign key module.
   ============================================================================ */

USE [db_NameSurname];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* If USE failed, the session is still in another database: stop here. */
IF DB_NAME() <> N'db_NameSurname'
    THROW 50002, N'Wrong database context. Expected db_NameSurname.', 1;

CREATE TABLE [dbo].[tbl_Employees]
(
    [Empl_ID]         int IDENTITY(1,1) NOT NULL,
    [Empl_FName]      nvarchar(50)      NOT NULL,
    [Empl_LName]      nvarchar(50)      NOT NULL,
    [Empl_BDate]      date              NOT NULL,
    [Empl_Name]       AS ([Empl_FName] + N' ' + [Empl_LName]),
    [Empl_Start_Date] date              NOT NULL,
    [Empl_Left_Date]  date              NULL,
    [Empl_Address]    nvarchar(100)     NULL,
    [Empl_City]       nvarchar(50)      NULL,
    [Empl_Province]   nvarchar(50)      NULL,
    [Empl_Phone]      varchar(20)       NULL,
    [Empl_Cell]       varchar(20)       NULL,
    [Empl_Email]      nvarchar(254)     NOT NULL,
    [Dept_ID]         int               NOT NULL,
    [Gender_ID]       int               NULL,
    [Title_ID]        int               NOT NULL,
    [Empl_Photo]      varbinary(max)    NULL,
    [Empl_CV]         nvarchar(max)     NULL,
    [Empl_CV_File]    varbinary(max)    NULL,
    [Empl_CV_Web]     nvarchar(400)     NULL,
    [Entered_ID]      int               NOT NULL,
    [Entered_Date]    datetime2(0)      NOT NULL
        CONSTRAINT [DF_tbl_Employees_Entered_Date] DEFAULT (SYSDATETIME()),
    [Is_Empl_Active]  bit               NOT NULL
        CONSTRAINT [DF_tbl_Employees_Is_Empl_Active] DEFAULT (1),

    CONSTRAINT [PK_tbl_Employees]
        PRIMARY KEY CLUSTERED ([Empl_ID]),

    CONSTRAINT [UQ_tbl_Employees_Empl_Email]
        UNIQUE ([Empl_Email]),

    CONSTRAINT [CK_tbl_Employees_BDate_Before_Start]
        CHECK ([Empl_BDate] < [Empl_Start_Date]),

    CONSTRAINT [CK_tbl_Employees_Left_Not_Before_Start]
        CHECK ([Empl_Left_Date] IS NULL OR [Empl_Left_Date] >= [Empl_Start_Date]),

    CONSTRAINT [CK_tbl_Employees_Inactive_Has_Left_Date]
        CHECK ([Is_Empl_Active] = 1 OR [Empl_Left_Date] IS NOT NULL)
);
GO
