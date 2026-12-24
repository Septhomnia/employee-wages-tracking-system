# Employee Wages Tracking Application (EWTA)

## Academic Purpose

Final group project for the Database Systems course in the Software Engineering
Program. The project covers relational database design, T-SQL implementation,
sample data population, and database modeling.

## Technology Stack

- Microsoft SQL Server 2025 Express
- T-SQL
- Database compatibility level 160, as specified in the course template

## Status

The project is complete. The final SQL script has been successfully executed on Microsoft SQL Server 2025 Express.

## Repository Layout

| Path | Contents |
|---|---|
| `sql/` | Modules `01` to `07`, run in numerical order |
| `release/` | Single-file version of the database script |
| `docs/` | Schema design, conceptual and logical models, test scenarios |
| `tests/` | Supplementary test scenarios that were not included in the final validated release and contain known issues. |

## Running the Scripts

Use SQL Server Management Studio with SQL Server 2025 Express and an account that
can create databases. Choose one of the two options:

- **Single file:** run `release/DBS1005-DBSystems-Project-EsraRuzgar-SQLScript.sql`.
  It creates `db_EsraRuzgar` and stops if that database already exists.
- **Modules:** run `sql/01` to `sql/07` in order. They use the database name
  `db_NameSurname`. If module `01` reports an error, do not run the others.

## Team

| Member | Contributions |
|---|---|
| Esra Rüzgar | Database and employees scripts, schema design, repository coordination |
| Belinay Biçen | Departments, users and lookups tables, foreign keys |
| Ecem Karadaş | Wages table, sample data, queries |
| Oğuz Pekmezci | Data models and testing |
