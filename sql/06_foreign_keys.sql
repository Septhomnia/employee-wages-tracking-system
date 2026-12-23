/* ============================================================================
   Employee Wages Tracking Application (EWTA)
   Module 06: Foreign keys

   Target:   Microsoft SQL Server 2025 Express
   Context:  Runs in [db_NameSurname], created by 01_create_database.sql.
   Order:    Run after all five tables have been created and filled with data.
   Checks:   WITH CHECK validates the existing rows, so every key is trusted.
             All keys use NO ACTION for update and delete.
   Safety:   Either all eight keys are created or none of them.
   ============================================================================ */

USE [db_NameSurname];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

/* If USE failed, the session is still in another database: stop here. */
IF DB_NAME() <> N'db_NameSurname'
    THROW 50002, N'Wrong database context. Expected db_NameSurname.', 1;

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
GO

SET XACT_ABORT OFF;
GO
