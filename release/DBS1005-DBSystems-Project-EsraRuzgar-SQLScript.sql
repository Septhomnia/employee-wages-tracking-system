/* Employee Wages Tracking Application (EWTA) */

SET NOEXEC OFF;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
EXEC sys.sp_set_session_context @key = N'ewta_database_created', @value = 0;
GO
USE [master];
GO

/****** Creating the Database ******/
DECLARE @Error nvarchar(2048);

IF DB_ID(N'db_EsraRuzgar') IS NOT NULL
BEGIN
    RAISERROR(N'Database db_EsraRuzgar already exists. Nothing was changed.', 16, 1);
    SET NOEXEC ON;
END;

BEGIN TRY
    CREATE DATABASE [db_EsraRuzgar];
    ALTER DATABASE [db_EsraRuzgar] SET COMPATIBILITY_LEVEL = 160;
    EXEC sys.sp_set_session_context @key = N'ewta_database_created', @value = 1;
END TRY
BEGIN CATCH
    SET @Error = ERROR_MESSAGE();
    RAISERROR(N'Database setup failed. The script stops here. %s', 16, 1, @Error);
END CATCH;
GO

/* Stop every later batch unless this run created the database. */
IF ISNULL(CONVERT(int, SESSION_CONTEXT(N'ewta_database_created')), 0) <> 1
    SET NOEXEC ON;
GO
USE [db_EsraRuzgar];
GO
IF DB_NAME() <> N'db_EsraRuzgar'
BEGIN
    RAISERROR(N'Wrong database context. The script stops here.', 16, 1);
    SET NOEXEC ON;
END;
GO

/****** Creating Tables and Primary Keys ******/
CREATE TABLE [dbo].[tbl_Employees]
(
    [Empl_ID]         int IDENTITY(1,1) NOT NULL,
    [Empl_FName]      nvarchar(50)      NOT NULL,
    [Empl_LName]      nvarchar(50)      NOT NULL,
    [Empl_BDate]      date              NOT NULL,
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

CREATE TABLE [dbo].[tbl_Wages]
(
    [Wage_ID]         int IDENTITY(1,1) NOT NULL,
    [Empl_ID]         int               NOT NULL,
    [Wage_Date]       date              NOT NULL,
    [Wage_Amount]     decimal(12,2)     NOT NULL,
    [Wage_Commission] decimal(12,2)     NOT NULL
        CONSTRAINT [DF_tbl_Wages_Wage_Commission] DEFAULT (0),
    [Month_ID]        int               NOT NULL,

    CONSTRAINT [PK_tbl_Wages] PRIMARY KEY CLUSTERED ([Wage_ID]),
    CONSTRAINT [CK_tbl_Wages_Amount] CHECK ([Wage_Amount] >= 0),
    CONSTRAINT [CK_tbl_Wages_Commission] CHECK ([Wage_Commission] >= 0),
    CONSTRAINT [CK_tbl_Wages_Month_ID] CHECK ([Month_ID] BETWEEN 1 AND 12)
);
GO

/****** Creating Calculation Fields ******/
ALTER TABLE [dbo].[tbl_Employees] ADD [Empl_Name] AS ([Empl_FName] + N' ' + [Empl_LName]);
ALTER TABLE [dbo].[tbl_Wages] ADD [Wage_Total] AS ([Wage_Amount] + [Wage_Commission]);
ALTER TABLE [dbo].[tbl_Wages] ADD [Wage_Year] AS (DATEPART(year, [Wage_Date]));
GO

/******* Entering Data ******/
SET XACT_ABORT ON;   -- any error rolls everything back

/* Salted SHA2_512 hashes of the classroom passwords (16-byte salt + hash). */
DECLARE @Psw1 varbinary(80) = 0xF254E3211B6305EFA7F725EC984252755D597D28481374708DEC284E10B621300CED56537BA34F614F516641894405D0773C9253035B0F3F7F88C91DA32C86EFB67077F713909C963ED8E7A5A274A0F6;
DECLARE @Psw2 varbinary(80) = 0xEE7262DCCE5C67982F4D31F6FCDBCB61625CC557032F8CD67D002036F6F72C6B207EBB384F74F37123D1C60EB5E7B01CEC86EC144FBE1D7C1A0EBE34818B865EC76EB0479CC0ED95D4C37309ED4CE2F9;
DECLARE @Psw3 varbinary(80) = 0xC55BA78B97299D17A8AA0DA2D0729CEF6BE6259FED9B23400E62BF886C757F095C3E8E4B68BDD0B345E77E79F33B28FEBE413CE11C564E984156AB47256049F7D8EDF36E1631E5B71943D7175E367B61;

BEGIN TRANSACTION;

INSERT INTO [dbo].[tbl_Lookups] ([LK_ID],[Gender],[Title],[City],[Province],[Country],[Month],[Role]) VALUES
 (1,  N'Erkek', N'VTY',         N'Kavacık',     N'İstanbul',  N'Türkiye',  N'Ocak',    N'Admin'),
 (2,  N'Kadın', N'Müdür',       N'Sincan',      N'Ankara',    N'ABD',      N'Şubat',   N'Veri'),
 (3,  NULL,     N'Muhasebeci',  N'Kdz. Ereğli', N'Bursa',     N'UK',       N'Mart',    N'Yönetici'),
 (4,  NULL,     N'Satış',       N'Alaplı',      N'Zonguldak', N'Kanada',   N'Nisan',   N'Raporcu'),
 (5,  NULL,     N'CIO',         N'Şişli',       N'Sakarya',   N'Meksika',  N'Mayıs',   N'Mühendis'),
 (6,  NULL,     N'CEO',         N'Ataşehir',    N'İzmir',     N'Almanya',  N'Haziran', NULL),
 (7,  NULL,     NULL,           N'Beykoz',      N'Kocaeli',   N'Brezilya', N'Temmuz',  NULL),
 (8,  NULL,     NULL,           N'Nülifer',     N'Bartın',    N'İsveç',    N'Ağustos', NULL),
 (9,  NULL, NULL, NULL, NULL, NULL, N'Eylül',  NULL),
 (10, NULL, NULL, NULL, NULL, NULL, N'Ekim',   NULL),
 (11, NULL, NULL, NULL, NULL, NULL, N'Kasım',  NULL),
 (12, NULL, NULL, NULL, NULL, NULL, N'Aralık', NULL);

SET IDENTITY_INSERT [dbo].[tbl_Users] ON;
INSERT INTO [dbo].[tbl_Users] ([User_ID],[User_Name],[User_Psw],[Role_ID]) VALUES
 (1, N'Mustafa', @Psw1, 1),
 (2, N'Admin',   @Psw2, 2),
 (3, N'Rapor',   @Psw3, 3);
SET IDENTITY_INSERT [dbo].[tbl_Users] OFF;

SET IDENTITY_INSERT [dbo].[tbl_Departments] ON;
INSERT INTO [dbo].[tbl_Departments] ([Dept_ID],[Dept_Name],[Dept_Phone],[Manager_ID]) VALUES
 (1, N'Bilgi İşlem', '3721112222', NULL),
 (2, N'Pazarlama',   '3722223333', NULL),
 (3, N'Satış',       '3723334444', NULL),
 (4, N'Muhasebe',    '3724445555', NULL),
 (5, N'Finans',      '3725556666', NULL);
SET IDENTITY_INSERT [dbo].[tbl_Departments] OFF;

SET IDENTITY_INSERT [dbo].[tbl_Employees] ON;
INSERT INTO [dbo].[tbl_Employees]
 ([Empl_ID],[Empl_FName],[Empl_LName],[Empl_BDate],[Empl_Start_Date],[Empl_Address],
  [Empl_City],[Empl_Province],[Empl_Phone],[Empl_Cell],[Empl_Email],
  [Dept_ID],[Gender_ID],[Title_ID],[Entered_ID])
VALUES
 (1, N'Mustafa', N'Coruh',  '1962-01-01', '2022-10-16', N'Upper St. No 1', N'Kdz. Ereğli', N'Zonguldak', '123 333 5555', '5371111222', N'mustafa.coruh@example.com', 1, 1, 1, 2),
 (2, N'Bugra',   N'Diniz',  '1998-01-01', '2022-10-16', N'Down St. No 1',  N'Kavacık',     N'İstanbul',  '123 444 6666', '5353333444', N'bugra.diniz@example.com',   3, 1, 2, 2),
 (3, N'Burak',   N'Oguz',   '1993-01-01', '2022-10-16', N'South St. No 1', N'Sincan',      N'Ankara',    '123 666 8888', '5371234567', N'burak.oguz@example.com',    2, 1, 3, 2),
 (4, N'Ayse',    N'Meliha', '1968-01-01', '2022-10-16', N'North St. No 1', N'Nülifer',     N'Bursa',     '123 999 0000', '5361234545', N'ayse.meliha@example.com',   4, 2, 4, 2);
SET IDENTITY_INSERT [dbo].[tbl_Employees] OFF;

UPDATE [dbo].[tbl_Departments]
SET [Manager_ID] = CASE [Dept_ID] WHEN 1 THEN 1 WHEN 2 THEN 2 WHEN 3 THEN 2 ELSE 3 END;

SET IDENTITY_INSERT [dbo].[tbl_Wages] ON;
INSERT INTO [dbo].[tbl_Wages] ([Wage_ID],[Empl_ID],[Wage_Date],[Wage_Amount],[Wage_Commission],[Month_ID]) VALUES
 (1,  1, '2021-10-07', 3540.00,    0.00,  7),
 (2,  1, '2021-10-08', 3540.00,    0.00,  8),
 (3,  1, '2021-10-09', 3540.00,    0.00,  9),
 (4,  1, '2021-10-10', 3540.00,    0.00, 10),
 (5,  1, '2021-10-11', 3540.00,    0.00, 11),
 (6,  1, '2021-10-12', 3540.00,    0.00, 12),
 (7,  2, '2021-10-11', 2500.00, 1200.00, 11),
 (8,  2, '2021-10-12', 2500.00, 1000.00, 12),
 (9,  3, '2021-10-12', 3000.00, 1000.00, 12),
 (10, 4, '2021-10-12', 3500.00,    0.00, 12);
SET IDENTITY_INSERT [dbo].[tbl_Wages] OFF;

COMMIT TRANSACTION;
GO

/******* Creating Table Foreign Keys and Defaults ******/
/* Default values are declared in the CREATE TABLE statements above. */
SET XACT_ABORT ON;
BEGIN TRANSACTION;

ALTER TABLE [dbo].[tbl_Users] WITH CHECK
    ADD CONSTRAINT [FK_tbl_Users_Role_ID]
        FOREIGN KEY ([Role_ID]) REFERENCES [dbo].[tbl_Lookups] ([LK_ID])
        ON UPDATE NO ACTION ON DELETE NO ACTION;

ALTER TABLE [dbo].[tbl_Departments] WITH CHECK
    ADD CONSTRAINT [FK_tbl_Departments_Manager_ID]
        FOREIGN KEY ([Manager_ID]) REFERENCES [dbo].[tbl_Employees] ([Empl_ID])
        ON UPDATE NO ACTION ON DELETE NO ACTION;

ALTER TABLE [dbo].[tbl_Employees] WITH CHECK
    ADD CONSTRAINT [FK_tbl_Employees_Dept_ID]
        FOREIGN KEY ([Dept_ID]) REFERENCES [dbo].[tbl_Departments] ([Dept_ID])
        ON UPDATE NO ACTION ON DELETE NO ACTION;

ALTER TABLE [dbo].[tbl_Employees] WITH CHECK
    ADD CONSTRAINT [FK_tbl_Employees_Gender_ID]
        FOREIGN KEY ([Gender_ID]) REFERENCES [dbo].[tbl_Lookups] ([LK_ID])
        ON UPDATE NO ACTION ON DELETE NO ACTION;

ALTER TABLE [dbo].[tbl_Employees] WITH CHECK
    ADD CONSTRAINT [FK_tbl_Employees_Title_ID]
        FOREIGN KEY ([Title_ID]) REFERENCES [dbo].[tbl_Lookups] ([LK_ID])
        ON UPDATE NO ACTION ON DELETE NO ACTION;

ALTER TABLE [dbo].[tbl_Employees] WITH CHECK
    ADD CONSTRAINT [FK_tbl_Employees_Entered_ID]
        FOREIGN KEY ([Entered_ID]) REFERENCES [dbo].[tbl_Users] ([User_ID])
        ON UPDATE NO ACTION ON DELETE NO ACTION;

ALTER TABLE [dbo].[tbl_Wages] WITH CHECK
    ADD CONSTRAINT [FK_tbl_Wages_Empl_ID]
        FOREIGN KEY ([Empl_ID]) REFERENCES [dbo].[tbl_Employees] ([Empl_ID])
        ON UPDATE NO ACTION ON DELETE NO ACTION;

ALTER TABLE [dbo].[tbl_Wages] WITH CHECK
    ADD CONSTRAINT [FK_tbl_Wages_Month_ID]
        FOREIGN KEY ([Month_ID]) REFERENCES [dbo].[tbl_Lookups] ([LK_ID])
        ON UPDATE NO ACTION ON DELETE NO ACTION;

COMMIT TRANSACTION;
SET XACT_ABORT OFF;
GO

/****** Querying Tables ******/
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

/* Restore normal execution for this query window. */
SET NOEXEC OFF;
GO
