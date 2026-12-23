/* ============================================================================
   Employee Wages Tracking Application (EWTA)
   Module 03: Lookups, Users and Departments tables

   Target:   Microsoft SQL Server 2025 Express
   Context:  Runs in [db_NameSurname], created by 01_create_database.sql.
   Order:    Run only after module 02 has succeeded.
   Keys:     Foreign keys for Role_ID and Manager_ID are created later by
             06_foreign_keys.sql, after data entry.
   ============================================================================ */

USE [db_NameSurname];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* If USE failed, the session is still in another database: stop here. */
IF DB_NAME() <> N'db_NameSurname'
    THROW 50002, N'Wrong database context. Expected db_NameSurname.', 1;

/* LK_ID is not an identity column. Its values are assigned explicitly, because
   rows 1 to 12 must hold the months January to December. */
CREATE TABLE [dbo].[tbl_Lookups]
(
    [LK_ID]    int           NOT NULL,
    [Gender]   nvarchar(20)  NULL,
    [Title]    nvarchar(100) NULL,
    [City]     nvarchar(50)  NULL,
    [Province] nvarchar(50)  NULL,
    [Country]  nvarchar(100) NULL,
    [Month]    nvarchar(20)  NULL,
    [Role]     nvarchar(50)  NULL,

    CONSTRAINT [PK_tbl_Lookups]
        PRIMARY KEY CLUSTERED ([LK_ID])
);

/* User_Psw holds a 16-byte salt followed by a 64-byte SHA2_512 hash. */
CREATE TABLE [dbo].[tbl_Users]
(
    [User_ID]   int IDENTITY(1,1) NOT NULL,
    [User_Name] nvarchar(50)      NOT NULL,
    [User_Psw]  varbinary(80)     NOT NULL,
    [Role_ID]   int               NOT NULL,

    CONSTRAINT [PK_tbl_Users]
        PRIMARY KEY CLUSTERED ([User_ID]),

    CONSTRAINT [UQ_tbl_Users_User_Name]
        UNIQUE ([User_Name])
);

/* Manager_ID is nullable, so departments can be entered before employees. */
CREATE TABLE [dbo].[tbl_Departments]
(
    [Dept_ID]    int IDENTITY(1,1) NOT NULL,
    [Dept_Name]  nvarchar(100)     NOT NULL,
    [Dept_Phone] varchar(20)       NULL,
    [Manager_ID] int               NULL,

    CONSTRAINT [PK_tbl_Departments]
        PRIMARY KEY CLUSTERED ([Dept_ID]),

    CONSTRAINT [UQ_tbl_Departments_Dept_Name]
        UNIQUE ([Dept_Name])
);
GO
