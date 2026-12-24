# Employee Wages Tracking Application (EWTA): Database Schema

Status: approved design, implemented in the `sql/` modules `01` to `07`.

**Source tags used in this document**

| Tag | Meaning |
|---|---|
| **[A]** | Explicit requirement in the project assignment |
| **[L]** | Shown in the instructor's lecture notes; guidance, not a stated requirement |
| **[D]** | Project design decision made by the team; not an instructor requirement |

Unless tagged otherwise, data types, lengths, nullability, constraints and column purposes are **[D]**.

## 1. Project scope and requirements

The project designs a database that records employees, their departments, their wage payments, application users and lookup values.

### 1.1 Assignment requirements

- **[A]** Five tables: `tbl_Employees`, `tbl_Wages`, `tbl_Departments`, `tbl_Users` and `tbl_Lookups`, with the listed column names.
- **[A]** Computed columns `Empl_Name`, `Wage_Total` and `Wage_Year`.
- **[A]** One T-SQL script that creates the database and tables and enters the data.
- **[A]** The script must run on SQL Server 2025 Express.
- **[A]** Database compatibility level 160, as set in the assignment template.
- **[A]** A technical user guide with conceptual, logical and physical models.

The database name `db_NameSurname` is **provisional** until the instructor confirms how a group should name it.

### 1.2 Out of scope

No additional tables, views, stored procedures, triggers or application code are planned. Database permissions for application roles are not part of this design.

## 2. Data dictionary

`NN` means `NOT NULL`. All table names and column names are **[A]**, except the correction described in section 8.1.

### 2.1 tbl_Lookups (8 columns)

| # | Column | Data type | Null | Key, default or rule | Purpose |
|---|---|---|---|---|---|
| 1 | LK_ID | int | NN | PK; value assigned explicitly | Identifier shared across categories **[L]** |
| 2 | Gender | nvarchar(20) | NULL | | Gender label |
| 3 | Title | nvarchar(100) | NULL | | Job title |
| 4 | City | nvarchar(50) | NULL | | City reference list |
| 5 | Province | nvarchar(50) | NULL | | Province reference list |
| 6 | Country | nvarchar(100) | NULL | | Country reference list |
| 7 | Month | nvarchar(20) | NULL | Rows 1 to 12 hold January to December | Month name |
| 8 | Role | nvarchar(50) | NULL | | Application user role |

**[L]** One row may hold a value in several category columns. Example of row 1:

| LK_ID | Gender | Title | City | Province | Country | Month | Role |
|---|---|---|---|---|---|---|---|
| 1 | Erkek | VTY | Kavacık | İstanbul | Türkiye | Ocak | Admin |

### 2.2 tbl_Users (4 columns)

| # | Column | Data type | Null | Key, default or rule | Purpose |
|---|---|---|---|---|---|
| 1 | User_ID | int IDENTITY(1,1) | NN | PK | User identifier |
| 2 | User_Name | nvarchar(50) | NN | UNIQUE | Login name |
| 3 | User_Psw | varbinary(80) | NN | 16-byte salt followed by 64-byte SHA2_512 hash | Demonstration password value |
| 4 | Role_ID | int | NN | FK to `tbl_Lookups.LK_ID` | User role |

`User_Psw` holds salted hashes of the classroom demonstration passwords shown in the source (see 8.2). This is not a production authentication system.

### 2.3 tbl_Departments (4 columns)

| # | Column | Data type | Null | Key, default or rule | Purpose |
|---|---|---|---|---|---|
| 1 | Dept_ID | int IDENTITY(1,1) | NN | PK | Department identifier |
| 2 | Dept_Name | nvarchar(100) | NN | UNIQUE | Department name |
| 3 | Dept_Phone | varchar(20) | NULL | | Department telephone |
| 4 | Manager_ID | int | NULL | FK to `tbl_Employees.Empl_ID` | Department manager |

### 2.4 tbl_Employees (23 columns)

| # | Column | Data type | Null | Key, default or rule | Purpose |
|---|---|---|---|---|---|
| 1 | Empl_ID | int IDENTITY(1,1) | NN | PK | Employee identifier |
| 2 | Empl_FName | nvarchar(50) | NN | | First name |
| 3 | Empl_LName | nvarchar(50) | NN | | Last name |
| 4 | Empl_BDate | date | NN | Earlier than `Empl_Start_Date` | Birth date |
| 5 | Empl_Name | computed, nvarchar(101) | computed | `Empl_FName + ' ' + Empl_LName` **[A]** | Full name |
| 6 | Empl_Start_Date | date | NN | | Employment start date |
| 7 | Empl_Left_Date | date | NULL | Not earlier than `Empl_Start_Date` | Departure date |
| 8 | Empl_Address | nvarchar(100) | NULL | | Street address |
| 9 | Empl_City | nvarchar(50) | NULL | Text, no FK **[L]** | City |
| 10 | Empl_Province | nvarchar(50) | NULL | Text, no FK **[L]** | Province |
| 11 | Empl_Phone | varchar(20) | NULL | | Telephone |
| 12 | Empl_Cell | varchar(20) | NULL | | Mobile telephone |
| 13 | Empl_Email | nvarchar(254) | NN | UNIQUE | Email address |
| 14 | Dept_ID | int | NN | FK to `tbl_Departments.Dept_ID` | Employee's department |
| 15 | Gender_ID | int | NULL | FK to `tbl_Lookups.LK_ID` | Gender |
| 16 | Title_ID | int | NN | FK to `tbl_Lookups.LK_ID` | Job title |
| 17 | Empl_Photo | varbinary(max) | NULL | | Photo file content |
| 18 | Empl_CV | nvarchar(max) | NULL | | CV as text |
| 19 | Empl_CV_File | varbinary(max) | NULL | | CV file content |
| 20 | Empl_CV_Web | nvarchar(400) | NULL | | CV web address |
| 21 | Entered_ID | int | NN | FK to `tbl_Users.User_ID` | User who entered the record |
| 22 | Entered_Date | datetime2(0) | NN | DEFAULT `SYSDATETIME()` | Date and time of entry |
| 23 | Is_Empl_Active | bit | NN | DEFAULT 1; value 0 requires `Empl_Left_Date` | Employment status |

### 2.5 tbl_Wages (8 columns)

| # | Column | Data type | Null | Key, default or rule | Purpose |
|---|---|---|---|---|---|
| 1 | Wage_ID | int IDENTITY(1,1) | NN | PK | Payment identifier |
| 2 | Empl_ID | int | NN | FK to `tbl_Employees.Empl_ID` | Employee who was paid |
| 3 | Wage_Date | date | NN | | Payment date |
| 4 | Wage_Amount | decimal(12,2) | NN | CHECK `>= 0` | Base wage |
| 5 | Wage_Commission | decimal(12,2) | NN | DEFAULT 0; CHECK `>= 0` | Commission |
| 6 | Wage_Total | computed, decimal(13,2) | computed | `Wage_Amount + Wage_Commission` **[A]** | Total payment |
| 7 | Month_ID | int | NN | FK to `tbl_Lookups.LK_ID`; CHECK 1 to 12 | Wage period month |
| 8 | Wage_Year | computed, int | computed | `DATEPART(year, Wage_Date)` **[A]** | Year of payment |

Total: 8 + 4 + 4 + 23 + 8 = **47 columns**.

## 3. Primary and foreign keys

Primary keys are required by the assignment template **[A]**.

| Table | Primary key |
|---|---|
| tbl_Lookups | LK_ID |
| tbl_Users | User_ID |
| tbl_Departments | Dept_ID |
| tbl_Employees | Empl_ID |
| tbl_Wages | Wage_ID |

| Foreign key column | References | Basis |
|---|---|---|
| tbl_Users.Role_ID | tbl_Lookups.LK_ID | [L] |
| tbl_Departments.Manager_ID | tbl_Employees.Empl_ID | [L] sample data |
| tbl_Employees.Dept_ID | tbl_Departments.Dept_ID | [L] |
| tbl_Employees.Gender_ID | tbl_Lookups.LK_ID | [L] |
| tbl_Employees.Title_ID | tbl_Lookups.LK_ID | [L] |
| tbl_Employees.Entered_ID | tbl_Users.User_ID | [D] |
| tbl_Wages.Empl_ID | tbl_Employees.Empl_ID | [L] |
| tbl_Wages.Month_ID | tbl_Lookups.LK_ID | [L] |

All foreign keys use `NO ACTION` for update and delete **[D]**. A referenced row cannot be deleted while other rows point to it. Employees who leave are marked inactive.

## 4. Relationship matrix and cardinalities

| Parent | Child (column) | Children per parent | Parents per child |
|---|---|---|---|
| tbl_Departments | tbl_Employees (Dept_ID) | 0..many | exactly 1 |
| tbl_Employees | tbl_Departments (Manager_ID) | 0..many | 0..1 |
| tbl_Employees | tbl_Wages (Empl_ID) | 0..many | exactly 1 |
| tbl_Users | tbl_Employees (Entered_ID) | 0..many | exactly 1 |
| tbl_Lookups | tbl_Users (Role_ID) | 0..many | exactly 1 |
| tbl_Lookups | tbl_Employees (Gender_ID) | 0..many | 0..1 |
| tbl_Lookups | tbl_Employees (Title_ID) | 0..many | exactly 1 |
| tbl_Lookups | tbl_Wages (Month_ID) | 0..many | exactly 1 |

**[L]** One employee may manage several departments. The design does not require a manager to belong to the managed department.

`tbl_Employees` and `tbl_Departments` reference each other. `Manager_ID` is nullable so that departments can be entered before their managers.

## 5. Constraints and computed columns

The constraints in 5.1 are **project design decisions [D]**, not explicit instructor requirements.

### 5.1 Constraints

| Table | Rule |
|---|---|
| tbl_Users | `User_Name` is unique |
| tbl_Departments | `Dept_Name` is unique |
| tbl_Employees | `Empl_Email` is unique |
| tbl_Employees | `Empl_BDate < Empl_Start_Date` |
| tbl_Employees | `Empl_Left_Date` is empty or `>= Empl_Start_Date` |
| tbl_Employees | `Is_Empl_Active = 1` or `Empl_Left_Date` is present |
| tbl_Employees | `Entered_Date` defaults to `SYSDATETIME()` |
| tbl_Employees | `Is_Empl_Active` defaults to 1 |
| tbl_Wages | `Wage_Amount >= 0` and `Wage_Commission >= 0` |
| tbl_Wages | `Wage_Commission` defaults to 0 |
| tbl_Wages | `Month_ID` is between 1 and 12 |

An active employee may have a future departure date.

### 5.2 Computed columns

| Column | Expression | Note |
|---|---|---|
| tbl_Employees.Empl_Name | `Empl_FName + ' ' + Empl_LName` | Cannot be `NULL` when both input columns are `NOT NULL`; empty strings are not prevented |
| tbl_Wages.Wage_Total | `Wage_Amount + Wage_Commission` | Both inputs are required |
| tbl_Wages.Wage_Year | `DATEPART(year, Wage_Date)` | Year of payment |

The three expressions are **[A]**. They are not persisted **[D]**: values are calculated when read.

### 5.3 Payment year and wage period

`Wage_Date` is the payment date and `Month_ID` is the wage period month **[D]**. They are independent.

`Wage_Year` comes from the payment date, so it **does not necessarily identify the year of the wage period**. For example, a December 2026 wage paid on 5 January 2027 has `Month_ID = 12` and `Wage_Year = 2027`. Reports must not read this as December 2027. The required columns do not store the period year separately.

## 6. Normalization analysis

- **First normal form:** satisfied, treating the address and the CV content as single values.
- **Second normal form:** satisfied. No non-key column depends on only part of a key.
- **Third normal form, computed columns:** the three computed columns are derived when read. They are not stored or edited separately, so they cannot become inconsistent with their inputs.
- **Third normal form, stored columns:** if a city always determines its province, storing both `Empl_City` and `Empl_Province` in `tbl_Employees` creates a transitive dependency. The design keeps both as required by the assignment.
- **Null values:** a nullable column does not by itself violate any normal form.

### 6.1 Limitations of the lookup table

The single lookup table is required by the assignment, and the shared-identifier layout follows the lecture notes.

- Values that share a row are unrelated to each other.
- A foreign key proves that a lookup row exists, not that the needed category column in that row has a value.
- Deleting or changing a row can affect several categories.
- Category labels are not forced to be unique.
- `City`, `Province` and `Country` are reference lists that no foreign key uses.

## 7. Data insertion order

1. `tbl_Lookups`
2. `tbl_Users`
3. `tbl_Departments`, with `Manager_ID` left empty
4. `tbl_Employees`
5. Update `tbl_Departments.Manager_ID`
6. `tbl_Wages`

Primary keys, unique rules, checks and defaults are defined with the tables. Foreign keys are added after data entry, following the order of the assignment template **[A]**. SQL Server then checks the existing rows.

## 8. Design decisions and limitations

### 8.1 Naming corrections [D]

| In the source documents | Used in this project | Reason |
|---|---|---|
| `Emp _Start_Date` | `Empl_Start_Date` | Removes a space and matches the `Empl_` prefix |
| `tbl_EmployeeWages` and `tbl_Wages` | `tbl_Wages` | Consistent with the assignment's table list |
| "Categories Table" | `tbl_Lookups` | The table name given in the same list |

The lecture notes also use other column names, such as `Title_Name`, `Month_Name` and `Wage_Paid_Date`. The assignment names take priority.

### 8.2 Sample data

The primary source is the EWTA dataset on **page 8** of the lecture notes, as the instructor requested. Page 121 repeats the same image.

- **Original source values** are in 8.2.1. They keep the original IDs, Turkish values, dates, amounts and spelling.
- **Values added by the team** are listed only in 8.2.2. They are not part of the source.
- Only rows and columns visible on page 8 are transcribed. Other values are not inferred from the image.
- Text columns that hold names and places use `nvarchar`, so Turkish characters such as ç, ğ, ı, İ, ö, ş and ü are preserved. The script must write Unicode literals with the `N` prefix and be saved in an encoding that SQL Server tools read correctly (UTF-8 with signature).
- When SQL modules are combined into the final file, Unicode encoding must be preserved. If a byte order mark (BOM) is used, it may appear **only at the very beginning** of the final file, not before each module.
- The source shows plain-text passwords. They are **not recorded in this repository**. Salted hashes are calculated outside it, and only the resulting `0x...` values are committed. Short passwords remain easy to guess from a hash.
- The names and telephone numbers come from the instructor's classroom sample. Use them only as demonstration data, do not contact the numbers and keep the repository private.

#### 8.2.1 Original source records (30)

Dates are written as `YYYY-MM-DD` (the source shows day.month.year). Amounts are in Turkish lira. `tbl_EmployeeWages` is recorded as `tbl_Wages`, and `Wage_Paid_Date` as `Wage_Date`.

**tbl_Lookups (8 rows)**

| LK_ID | Gender | Title | City | Province | Country | Month | Role |
|---|---|---|---|---|---|---|---|
| 1 | Erkek | VTY | Kavacık | İstanbul | Türkiye | Ocak | Admin |
| 2 | Kadın | Müdür | Sincan | Ankara | ABD | Şubat | Veri |
| 3 | NULL | Muhasebeci | Kdz. Ereğli | Bursa | UK | Mart | Yönetici |
| 4 | NULL | Satış | Alaplı | Zonguldak | Kanada | Nisan | Raporcu |
| 5 | NULL | CIO | Şişli | Sakarya | Meksika | Mayıs | Mühendis |
| 6 | NULL | CEO | Ataşehir | İzmir | Almanya | Haziran | NULL |
| 7 | NULL | NULL | Beykoz | Kocaeli | Brezilya | Temmuz | NULL |
| 8 | NULL | NULL | Nülifer | Bartın | İsveç | Ağustos | NULL |

**tbl_Users (3 rows; `User_Psw` omitted)**

| User_ID | User_Name | Role_ID |
|---|---|---|
| 1 | Mustafa | 1 |
| 2 | Admin | 2 |
| 3 | Rapor | 3 |

**tbl_Departments (5 rows)**

| Dept_ID | Dept_Name | Dept_Phone | Manager_ID |
|---|---|---|---|
| 1 | Bilgi İşlem | 3721112222 | 1 |
| 2 | Pazarlama | 3722223333 | 2 |
| 3 | Satış | 3723334444 | 2 |
| 4 | Muhasebe | 3724445555 | 3 |
| 5 | Finans | 3725556666 | 3 |

**tbl_Employees (4 rows)**

| Empl_ID | Empl_FName | Empl_LName | Empl_BDate | Empl_Start_Date | Empl_Left_Date | Empl_Address |
|---|---|---|---|---|---|---|
| 1 | Mustafa | Coruh | 1962-01-01 | 2022-10-16 | NULL | Upper St. No 1 |
| 2 | Bugra | Diniz | 1998-01-01 | 2022-10-16 | NULL | Down St. No 1 |
| 3 | Burak | Oguz | 1993-01-01 | 2022-10-16 | NULL | South St. No 1 |
| 4 | Ayse | Meliha | 1968-01-01 | 2022-10-16 | NULL | North St. No 1 |

| Empl_ID | Empl_City | Empl_Province | Empl_Phone | Empl_Cell | Dept_ID | Gender_ID | Title_ID |
|---|---|---|---|---|---|---|---|
| 1 | Kdz. Ereğli | Zonguldak | 123 333 5555 | 5371111222 | 1 | 1 | 1 |
| 2 | Kavacık | İstanbul | 123 444 6666 | 5353333444 | 3 | 1 | 2 |
| 3 | Sincan | Ankara | 123 666 8888 | 5371234567 | 2 | 1 | 3 |
| 4 | Nülifer | Bursa | 123 999 0000 | 5361234545 | 4 | 2 | 4 |

**tbl_Wages (10 rows)**

`Wage_Total` and `Wage_Year` are computed. They are expected results, not values to insert.

| Wage_ID | Empl_ID | Wage_Date | Wage_Amount | Wage_Commission | Month_ID | Wage_Total | Wage_Year |
|---|---|---|---|---|---|---|---|
| 1 | 1 | 2021-10-07 | 3540.00 | 0.00 | 7 | 3540.00 | 2021 |
| 2 | 1 | 2021-10-08 | 3540.00 | 0.00 | 8 | 3540.00 | 2021 |
| 3 | 1 | 2021-10-09 | 3540.00 | 0.00 | 9 | 3540.00 | 2021 |
| 4 | 1 | 2021-10-10 | 3540.00 | 0.00 | 10 | 3540.00 | 2021 |
| 5 | 1 | 2021-10-11 | 3540.00 | 0.00 | 11 | 3540.00 | 2021 |
| 6 | 1 | 2021-10-12 | 3540.00 | 0.00 | 12 | 3540.00 | 2021 |
| 7 | 2 | 2021-10-11 | 2500.00 | 1200.00 | 11 | 3700.00 | 2021 |
| 8 | 2 | 2021-10-12 | 2500.00 | 1000.00 | 12 | 3500.00 | 2021 |
| 9 | 3 | 2021-10-12 | 3000.00 | 1000.00 | 12 | 4000.00 | 2021 |
| 10 | 4 | 2021-10-12 | 3500.00 | 0.00 | 12 | 3500.00 | 2021 |

#### 8.2.2 Values added by the team

**Lookup rows 9 to 12.** These months are needed by 8 of the 10 wage records. All other category columns in these rows are `NULL`.

| LK_ID | Month |
|---|---|
| 9 | Eylül |
| 10 | Ekim |
| 11 | Kasım |
| 12 | Aralık |

**Employee values not visible in the source**

| Empl_ID | Empl_Email (fictional) | Entered_ID |
|---|---|---|
| 1 | mustafa.coruh@example.com | 2 |
| 2 | bugra.diniz@example.com | 2 |
| 3 | burak.oguz@example.com | 2 |
| 4 | ayse.meliha@example.com | 2 |

- `Entered_Date` and `Is_Empl_Active` use their defaults.
- `Empl_Photo`, `Empl_CV`, `Empl_CV_File` and `Empl_CV_Web` are `NULL`.
- `Empl_Name` is computed.

#### 8.2.3 Source inconsistencies, preserved as shown

| Inconsistency | Detail |
|---|---|
| Wages predate employment | All 10 payments are dated October 2021; all four employees start on 2022-10-16 |
| Months paid early | November and December wages are dated October 2021 |
| Roles and user names | User `Admin` has role `Veri`; user `Rapor` has role `Yönetici`, not `Raporcu` |
| Titles and departments | Some titles do not match the department, for example title `Satış` in department `Muhasebe` |
| Spelling | `Nülifer` is kept as shown |

### 8.3 Limitations

- The design does not prevent two wage records for the same employee and month, because no such rule is required.
- A single salted SHA2_512 hash is not sufficient for production password storage.
- `Role_ID` records a role but grants no database permissions.
- Wages, birth dates and CV content are sensitive. A real system would need access control.

## 9. Required validation scenarios

Run these after the data is loaded, on a test copy or inside transactions that are rolled back.

### 9.1 Build and data

| ID | Scenario | Expected result |
|---|---|---|
| V01 | Run the full script on a clean SQL Server 2025 Express instance | Completes without errors |
| V02 | Check the compatibility level | 160 |
| V03 | Compare tables and columns with section 2 | 5 tables, 47 columns |
| V04 | Query every table | Every table contains data |
| V05 | Compare computed values with their inputs | All three match |
| V06 | Try to write a value into a computed column | Rejected |
| V07 | Read back Turkish characters | Unchanged |
| V08 | Omit columns that have defaults | Defaults are applied |

### 9.2 Keys and constraints

| ID | Scenario | Expected result |
|---|---|---|
| V09 | For each of the eight foreign keys separately, change only that column in an existing valid row to an ID with no parent row (procedure below) | Rejected by the intended foreign key, named in the error |
| V10 | Delete a referenced lookup, user, department or employee | Rejected |
| V11 | Repeat a primary key, user name, department name or email | Rejected |
| V12 | Birth date equal to or after start date | Rejected |
| V13 | Departure date before start date | Rejected |
| V14 | Inactive employee without a departure date | Rejected |
| V15 | Active employee with a future departure date | Accepted |
| V16 | Negative wage amount or commission | Rejected |
| V17 | Make sure lookup row 13 exists (add it temporarily if not), then use `Month_ID = 13` | Rejected by the range check |
| V18 | `Month_ID` differs from the month of `Wage_Date` | Accepted |
| V19 | One employee manages two departments | Accepted |
| V20 | December wage paid in January | `Month_ID` 12, `Wage_Year` of the payment |

**V09 procedure:** run each of the eight cases in its own transaction and roll it back. Keep every other value valid, so that no `NOT NULL`, unique or check rule causes the failure. `tbl_Wages.Month_ID` also has a range check that would reject a missing ID such as 999. For that case only, disable the range check inside the transaction before the update; the rollback restores it.

### 9.3 Lookup rows with an empty category

A foreign key **accepts** these references, so each needs a verification query that joins to `tbl_Lookups` and lists rows whose category value is `NULL`.

| ID | Test setup (rolled back afterwards) | Expected result |
|---|---|---|
| V21 | `Gender_ID` points to a row where `Gender` is `NULL` | Accepted by the key; reported by the query |
| V22 | `Title_ID` points to a row where `Title` is `NULL` | Accepted by the key; reported by the query |
| V23 | `Role_ID` points to a row where `Role` is `NULL` | Accepted by the key; reported by the query |
| V24 | Clear `Month` in a lookup row used by a wage | Accepted; reported by the query |
| V25 | Run all four queries on the delivered data | No rows returned |

### 9.4 Schema and lookup verification

Run these on the delivered database, after all test transactions have been rolled back.

| ID | Scenario | Expected result |
|---|---|---|
| V26 | Inspect the foreign keys in `sys.foreign_keys` and their columns | All eight keys in section 3 exist; each is enabled (`is_disabled = 0`) and trusted (`is_not_trusted = 0`) |
| V27 | List the lookup rows that have a `Month` value, ordered by `LK_ID` | Exactly 12 rows: IDs 1 to 12 are Ocak, Şubat, Mart, Nisan, Mayıs, Haziran, Temmuz, Ağustos, Eylül, Ekim, Kasım, Aralık in order |
