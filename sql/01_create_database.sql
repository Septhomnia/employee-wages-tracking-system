/* ============================================================================
   Employee Wages Tracking Application (EWTA)
   Module 01: Create database

   Target:   Microsoft SQL Server 2025 Express
   Tool:     SSMS Query Editor (SQLCMD Mode is not required).
   Context:  Runs in [master]. Requires permission to create a database.
   Order:    Run first, then 02_employees.sql.
   Safety:   Stops if the database already exists. An existing database is
             never dropped. If this module reports an error, do not run the
             later modules.
   Name:     db_NameSurname is provisional until the group naming rule is
             confirmed.
   ============================================================================ */

USE [master];
GO

/* One batch with no explicit transaction: CREATE DATABASE does not allow one. */
IF DB_ID(N'db_NameSurname') IS NOT NULL
    THROW 50001, N'Database db_NameSurname already exists. Nothing was changed.', 1;

DECLARE @DatabaseCreated bit = 0;

BEGIN TRY
    CREATE DATABASE [db_NameSurname];
    SET @DatabaseCreated = 1;

    ALTER DATABASE [db_NameSurname] SET COMPATIBILITY_LEVEL = 160;
END TRY
BEGIN CATCH
    IF @DatabaseCreated = 0
        PRINT N'CREATE DATABASE failed. Do not run the later modules.';
    ELSE
        PRINT N'db_NameSurname was created, but setting compatibility level 160 failed. '
            + N'It was not dropped. Do not run the later modules.';

    THROW;  /* Re-raise the original error. */
END CATCH;
GO
