# Restaurant Management Database

A generic academic SQL project using SQLite and a Python command-line application. All branches, people, bookings and prices are fictional. No external Python packages or database server are required. Use Python 3.10 or later with the `sqlite3` module available.

## Start here (Windows)

Extract the ZIP, open the `Restaurant_Management_Project` folder, type `cmd` in File Explorer's address bar and press Enter. Run:

```bat
python app.py sales --date 2026-11-20
```

If Windows uses the Python launcher, replace `python` with `py` in every command. On macOS/Linux, use `python3` if needed. No installation commands are needed beyond a suitable Python installation.

The included `restaurant.db` is already populated. Read `Restaurant_Management_Report.docx` or its PDF for the design, normalization, SQL and verified results.

## Files

| File | Purpose |
|---|---|
| `restaurant.db` | Ready-to-open SQLite database |
| `sql/01_schema.sql` | Complete DDL: 13 tables, indexes, validation triggers and a view |
| `sql/02_seed.sql` | All fictional INSERT data, 1–50 rows per table |
| `sql/03_queries.sql` | Eleven numbered reporting queries |
| `app.py` | Parameterized queries, availability, reservations and transactional order entry |
| `build_database.py` | Builds a new database without overwriting an existing file |
| `test_project.py` | Behaviour and integrity tests on temporary databases |
| `capture_evidence.py` | Reproduces CSV query results, CLI output and test log |
| `diagrams/` | ER diagrams in PNG/PDF and editable Graphviz source |
| `evidence/` | Actual captured output from the delivered seed data |
| `WALKTHROUGH_EL.md` | Short Greek explanation and demonstration steps |

## Read-only application commands

```bat
python app.py menu
python app.py sales --date 2026-11-20
python app.py shifts --date 2026-11-20
python app.py availability --branch 1 --start "2026-11-20 18:00:00" --end "2026-11-20 20:00:00" --party 4
```

Dates are fixed deliberately so the demo remains reproducible. Availability returns table 4, even though it has a cancelled booking.

## Rebuild and test

```bat
python build_database.py --db restaurant_fresh.db
python -m unittest -v test_project
```

The builder refuses to overwrite an existing file. Choose another filename when repeating it. Tests create and remove temporary databases; they do not change `restaurant.db`.

## Write demonstration on a separate database

Create `restaurant_fresh.db` as above first. These commands change that copy:

```bat
python app.py --db restaurant_fresh.db add-order --table 1 --shift 1 --at "2026-11-20 12:30:00" --item 11:2 --item 41:2
python app.py --db restaurant_fresh.db reserve --customer 1 --table 4 --start "2026-11-20 18:00:00" --end "2026-11-20 20:00:00" --party 4
```

Repeat the reservation command to demonstrate rejection of an overlapping booking. New orders are `open` and do not contribute to paid revenue. Payment status can be updated using SQL on the demonstration copy; there is no payment-processing integration.

## Open with a database GUI

In DB Browser for SQLite (if installed), choose **Open Database** and select `restaurant.db`. In **Execute SQL**, run `PRAGMA foreign_keys = ON;` before making changes on each connection. **Browse Data** shows each table. Run individual statements from `sql/03_queries.sql` to inspect their result grids. To recreate manually, open a new empty database and run `01_schema.sql` followed by `02_seed.sql` in that order.

Do not run schema or seed scripts on the already populated database. `CREATE DATABASE` and `USE` are intentionally absent because this is SQLite SQL.

## Scope and access control

The application opens reporting connections in read-only mode, enables foreign keys on every connection, and binds user inputs through SQL parameters. It does **not** implement authenticated users or production role authorization. StaffRole represents job duties, not login permissions. SQLite does not support SQL `CREATE USER`, `GRANT` or `REVOKE`; the report describes filesystem access and a proposed production permission model honestly.

The project models single-table reservations and one branch assignment per employee. Large events use one sufficiently large table. Menu prices are shared across branches. Times are local restaurant time in `YYYY-MM-DD HH:MM:SS` format, without timezone/DST conversion. Revenue is the sum of recorded paid order lines, not a tax, discount, refund or accounting system. No inventory, payroll, web interface or kitchen workflow is claimed.

## Reproduce evidence

```bat
python capture_evidence.py
```

This refreshes evidence files from `restaurant.db` and runs tests. The submitted seed database must remain unchanged to reproduce the supplied numerical results.

## Submission

Submit the report plus the ZIP if the course accepts a project archive. Keep the SQL, database and application together. The package covers the supplied template's design, implementation, data, SQL queries/view and application sections. The course's current upload format and any separate DBMS requirement were not provided.
