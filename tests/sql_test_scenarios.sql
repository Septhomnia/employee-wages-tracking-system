USE db_NameSurname; -- Insert Database Name
GO

SET NOCOUNT ON;

PRINT '=== EWTA DATABASE QA TEST EXECUTION ===';

DECLARE @TableCount INT;
SELECT @TableCount = COUNT(*)
FROM sys.tables
WHERE name IN ('tbl_Departments', 'tbl_Employees', 'tbl_Wages', 'tbl_Users', 'tbl_Lookups');

IF @TableCount = 5
BEGIN
    PRINT '[PASS] TC-01: All 5 core tables exist.';
END
ELSE
BEGIN
    PRINT '[FAIL] TC-01: Missing core tables. Found: ' + CAST(@TableCount AS VARCHAR(10));
END

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @LookupID INT;
    DECLARE @UserID INT;
    DECLARE @DeptID INT;
    DECLARE @EmplID INT;
    DECLARE @WageID INT;
    DECLARE @CalcName NVARCHAR(200);
    DECLARE @CalcTotal DECIMAL(12,2);
    DECLARE @CalcYear INT;

    INSERT INTO tbl_Lookups (Gender, Title, City, Province, Country, [Month], [Role])
    VALUES ('Male', 'Engineer', 'Istanbul', 'Marmara', 'Turkey', 'March', 'Admin');
    SET @LookupID = SCOPE_IDENTITY();

    INSERT INTO tbl_Users (User_Name, User_Psw, Role_ID)
    VALUES ('qa_test_user_01', 'TestPass123!', @LookupID);
    SET @UserID = SCOPE_IDENTITY();

    INSERT INTO tbl_Departments (Dept_Name, Dept_Phone)
    VALUES ('QA Test Department', '02120000000');
    SET @DeptID = SCOPE_IDENTITY();

    INSERT INTO tbl_Employees (
        Empl_FName, Empl_LName, Empl_BDate, Empl_Start_Date,
        Empl_Address, Empl_City, Empl_Province, Empl_Phone, Empl_Cell, Empl_Email,
        Dept_ID, Gender_ID, Title_ID, Entered_ID, Entered_Date, Is_Empl_Active
    )
    VALUES (
        'Ali', 'Yilmaz', '1995-05-10', '2024-01-15',
        'Test Street No 1', 'Istanbul', 'Marmara', '02121112233', '05321112233', 'ali.qa@ewta.local',
        @DeptID, @LookupID, @LookupID, @UserID, GETDATE(), 1
    );
    SET @EmplID = SCOPE_IDENTITY();

    INSERT INTO tbl_Wages (Empl_ID, Wage_Date, Wage_Amount, Wage_Commission, Month_ID)
    VALUES (@EmplID, '2026-03-01', 50000.00, 5000.00, @LookupID);
    SET @WageID = SCOPE_IDENTITY();

    SELECT @CalcName = Empl_Name FROM tbl_Employees WHERE Empl_ID = @EmplID;
    SELECT @CalcTotal = Wage_Total, @CalcYear = Wage_Year FROM tbl_Wages WHERE Wage_ID = @WageID;

    IF @CalcName = 'Ali Yilmaz' AND @CalcTotal = 55000.00 AND @CalcYear = 2026
    BEGIN
        PRINT '[PASS] TC-02: Computed columns (Empl_Name, Wage_Total, Wage_Year) calculated accurately.';
    END
    ELSE
    BEGIN
        PRINT '[FAIL] TC-02: Computed column mismatch.';
    END

    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END
    PRINT '[FAIL] TC-02: Unexpected error - ' + ERROR_MESSAGE();
END CATCH

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @UQLookupID INT;
    INSERT INTO tbl_Lookups (Gender, Title, City, Province, Country, [Month], [Role])
    VALUES ('Female', 'Analyst', 'Ankara', 'Central', 'Turkey', 'April', 'HR');
    SET @UQLookupID = SCOPE_IDENTITY();

    INSERT INTO tbl_Users (User_Name, User_Psw, Role_ID)
    VALUES ('duplicate_qa_user', 'Pass123!', @UQLookupID);

    INSERT INTO tbl_Users (User_Name, User_Psw, Role_ID)
    VALUES ('duplicate_qa_user', 'Pass456!', @UQLookupID);

    PRINT '[FAIL] TC-03: Duplicate User_Name was allowed.';

    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END

    IF ERROR_NUMBER() IN (2627, 2601)
    BEGIN
        PRINT '[PASS] TC-03: Duplicate User_Name blocked by UNIQUE constraint.';
    END
    ELSE
    BEGIN
        PRINT '[FAIL] TC-03: Unexpected error - ' + ERROR_MESSAGE();
    END
END CATCH

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @FKLookupID INT;
    DECLARE @FKUserID INT;

    INSERT INTO tbl_Lookups (Gender, Title, City, Province, Country, [Month], [Role])
    VALUES ('Male', 'Developer', 'Izmir', 'Aegean', 'Turkey', 'May', 'User');
    SET @FKLookupID = SCOPE_IDENTITY();

    INSERT INTO tbl_Users (User_Name, User_Psw, Role_ID)
    VALUES ('fk_test_user', 'Pass123!', @FKLookupID);
    SET @FKUserID = SCOPE_IDENTITY();

    INSERT INTO tbl_Employees (
        Empl_FName, Empl_LName, Empl_BDate, Empl_Start_Date,
        Empl_Address, Empl_City, Empl_Province, Empl_Phone, Empl_Cell, Empl_Email,
        Dept_ID, Gender_ID, Title_ID, Entered_ID, Entered_Date, Is_Empl_Active
    )
    VALUES (
        'Can', 'Demir', '1994-02-20', '2025-01-10',
        'Test Ave', 'Izmir', 'Aegean', '02321112233', '05331112233', 'can.qa@ewta.local',
        999999, @FKLookupID, @FKLookupID, @FKUserID, GETDATE(), 1
    );

    PRINT '[FAIL] TC-04: Invalid Dept_ID was allowed in tbl_Employees.';

    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END

    IF ERROR_NUMBER() = 547
    BEGIN
        PRINT '[PASS] TC-04: Invalid Dept_ID blocked by Foreign Key constraint.';
    END
    ELSE
    BEGIN
        PRINT '[FAIL] TC-04: Unexpected error - ' + ERROR_MESSAGE();
    END
END CATCH

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @WageLookupID INT;
    INSERT INTO tbl_Lookups (Gender, Title, City, Province, Country, [Month], [Role])
    VALUES ('Female', 'Manager', 'Bursa', 'Marmara', 'Turkey', 'June', 'Manager');
    SET @WageLookupID = SCOPE_IDENTITY();

    INSERT INTO tbl_Wages (Empl_ID, Wage_Date, Wage_Amount, Wage_Commission, Month_ID)
    VALUES (999999, '2026-06-01', 45000.00, 2000.00, @WageLookupID);

    PRINT '[FAIL] TC-05: Invalid Empl_ID was allowed in tbl_Wages.';

    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END

    IF ERROR_NUMBER() = 547
    BEGIN
        PRINT '[PASS] TC-05: Invalid Empl_ID blocked by Foreign Key constraint.';
    END
    ELSE
    BEGIN
        PRINT '[FAIL] TC-05: Unexpected error - ' + ERROR_MESSAGE();
    END
END CATCH

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @DelLookupID INT;
    DECLARE @DelUserID INT;
    DECLARE @DelDeptID INT;
    DECLARE @DelEmplID INT;

    INSERT INTO tbl_Lookups (Gender, Title, City, Province, Country, [Month], [Role])
    VALUES ('Male', 'Specialist', 'Istanbul', 'Marmara', 'Turkey', 'July', 'Admin');
    SET @DelLookupID = SCOPE_IDENTITY();

    INSERT INTO tbl_Users (User_Name, User_Psw, Role_ID)
    VALUES ('del_test_user', 'Pass123!', @DelLookupID);
    SET @DelUserID = SCOPE_IDENTITY();

    INSERT INTO tbl_Departments (Dept_Name, Dept_Phone)
    VALUES ('Delete Test Dept', '02129998877');
    SET @DelDeptID = SCOPE_IDENTITY();

    INSERT INTO tbl_Employees (
        Empl_FName, Empl_LName, Empl_BDate, Empl_Start_Date,
        Empl_Address, Empl_City, Empl_Province, Empl_Phone, Empl_Cell, Empl_Email,
        Dept_ID, Gender_ID, Title_ID, Entered_ID, Entered_Date, Is_Empl_Active
    )
    VALUES (
        'Mert', 'Kaya', '1993-08-12', '2023-06-01',
        'Test Blvd', 'Istanbul', 'Marmara', '02123334455', '05343334455', 'mert.qa@ewta.local',
        @DelDeptID, @DelLookupID, @DelLookupID, @DelUserID, GETDATE(), 1
    );
    SET @DelEmplID = SCOPE_IDENTITY();

    INSERT INTO tbl_Wages (Empl_ID, Wage_Date, Wage_Amount, Wage_Commission, Month_ID)
    VALUES (@DelEmplID, '2026-07-01', 40000.00, 1000.00, @DelLookupID);

    DELETE FROM tbl_Employees WHERE Empl_ID = @DelEmplID;

    PRINT '[FAIL] TC-06: Employee with existing wage records was deleted without restriction.';

    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END

    IF ERROR_NUMBER() = 547
    BEGIN
        PRINT '[PASS] TC-06: Deleting an employee with linked wage records blocked by FK constraint.';
    END
    ELSE
    BEGIN
        PRINT '[FAIL] TC-06: Unexpected error - ' + ERROR_MESSAGE();
    END
END CATCH

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @ChkLookupID INT;
    DECLARE @ChkUserID INT;
    DECLARE @ChkDeptID INT;
    DECLARE @ChkEmplID INT;

    INSERT INTO tbl_Lookups (Gender, Title, City, Province, Country, [Month], [Role])
    VALUES ('Female', 'Engineer', 'Istanbul', 'Marmara', 'Turkey', 'August', 'Admin');
    SET @ChkLookupID = SCOPE_IDENTITY();

    INSERT INTO tbl_Users (User_Name, User_Psw, Role_ID)
    VALUES ('chk_test_user', 'Pass123!', @ChkLookupID);
    SET @ChkUserID = SCOPE_IDENTITY();

    INSERT INTO tbl_Departments (Dept_Name, Dept_Phone)
    VALUES ('Check Test Dept', '02124445566');
    SET @ChkDeptID = SCOPE_IDENTITY();

    INSERT INTO tbl_Employees (
        Empl_FName, Empl_LName, Empl_BDate, Empl_Start_Date,
        Empl_Address, Empl_City, Empl_Province, Empl_Phone, Empl_Cell, Empl_Email,
        Dept_ID, Gender_ID, Title_ID, Entered_ID, Entered_Date, Is_Empl_Active
    )
    VALUES (
        'Ece', 'Aydin', '1996-11-05', '2024-04-01',
        'Test Rd', 'Istanbul', 'Marmara', '02125556677', '05355556677', 'ece.qa@ewta.local',
        @ChkDeptID, @ChkLookupID, @ChkLookupID, @ChkUserID, GETDATE(), 1
    );
    SET @ChkEmplID = SCOPE_IDENTITY();

    INSERT INTO tbl_Wages (Empl_ID, Wage_Date, Wage_Amount, Wage_Commission, Month_ID)
    VALUES (@ChkEmplID, '2026-08-01', -5000.00, 0.00, @ChkLookupID);

    PRINT '[FAIL] TC-07: Negative Wage_Amount was allowed.';

    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END

    IF ERROR_NUMBER() = 547
    BEGIN
        PRINT '[PASS] TC-07: Negative Wage_Amount blocked by CHECK constraint.';
    END
    ELSE
    BEGIN
        PRINT '[FAIL] TC-07: Unexpected error - ' + ERROR_MESSAGE();
    END
END CATCH

BEGIN TRY
    DECLARE @JoinCount INT;

    SELECT @JoinCount = COUNT(*)
    FROM tbl_Employees e
    INNER JOIN tbl_Departments d ON e.Dept_ID = d.Dept_ID
    INNER JOIN tbl_Users u ON e.Entered_ID = u.User_ID
    INNER JOIN tbl_Lookups lg ON e.Gender_ID = lg.LK_ID
    INNER JOIN tbl_Lookups lt ON e.Title_ID = lt.LK_ID
    LEFT JOIN tbl_Wages w ON e.Empl_ID = w.Empl_ID;

    PRINT '[PASS] TC-08: Multi-table relational JOIN executed successfully. Rows returned: ' + CAST(@JoinCount AS VARCHAR(10));
END TRY
BEGIN CATCH
    PRINT '[FAIL] TC-08: Relational JOIN query failed - ' + ERROR_MESSAGE();
END CATCH

PRINT '=== QA TEST EXECUTION COMPLETED ===';
GO