/* Module 05: sample data (database_schema.md, 8.2).
   Run after all tables exist and before the foreign keys are added. */

USE [db_NameSurname];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF DB_NAME() <> N'db_NameSurname'
    THROW 50002, N'Wrong database context. Expected db_NameSurname.', 1;
GO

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
