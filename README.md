# Restaurant Management Database

A relational database project for managing restaurant branches, staff shifts, menus, reservations, events and food orders.

Built with **SQLite** and a **Python command-line application**, the project demonstrates database design, normalization to third normal form (3NF), SQL reporting, integrity constraints and automated testing.

All names, bookings and prices are fictional.

## My contribution

Individual coursework project covering database design, SQL implementation and reporting, a Python command-line application, testing and documentation.

## Features

- **Restaurant branches and tables:** branch-specific table numbers and seating capacity.
- **Staff and shifts:** multiple duties per employee, shift schedules and working-hour reports.
- **Menu management:** categorized products, prices and availability.
- **Reservations and events:** capacity checks and prevention of overlapping bookings.
- **Order entry:** transactional insertion of orders and their items.
- **Historical prices:** order lines retain their selling price when menu prices change.
- **Reporting:** daily and monthly paid sales, employee order counts and popular menu items.

The database contains **13 tables**, **11 reporting queries**, an `OrderSummary` view and validation triggers.

## Database design

![Restaurant database entity–relationship diagram](diagrams/ER_Full.png)

**PK** identifies a primary key; **FK** identifies a foreign key. Tables such as `OrderItem` and `EmployeeRole` use composite primary keys to resolve many-to-many relationships.

The database design separates branch, employee, category and booking details into their own relations. The report explains the functional dependencies and normalization process.

[View the complete ER diagram as a PDF](diagrams/ER_Full.pdf)

## Quick start

### Requirements

- Python 3.10 or later with the `sqlite3` module available.
- Git, if cloning the repository.

No external Python packages or database server are required.

### Clone and run

```bash
git clone https://github.com/tsifopanopoulouelisavet/restaurant-management-database.git
cd restaurant-management-database
python app.py sales --date 2026-11-20
```

On Windows, use `py` if that is your Python launcher. On macOS or Linux, use `python3` if needed.

The included `restaurant.db` is already populated.

### Example results

For 20 November 2026, the sales command returns:

| Branch | Paid orders | Revenue |
|---|---:|---:|
| Central Branch | 13 | €472.45 |
| Harbour Branch | 6 | €224.75 |

Only orders marked `paid` contribute to revenue. Fixed demonstration dates keep the results reproducible.

## Application commands

Run each command separately.

### Display the available menu

```bash
python app.py menu
```

### Show daily paid sales

```bash
python app.py sales --date 2026-11-20
```

### Show staff shifts

```bash
python app.py shifts --date 2026-11-20
```

### Find an available table

```bash
python app.py availability --branch 1 --start "2026-11-20 18:00:00" --end "2026-11-20 20:00:00" --party 4
```

This example returns table 4. Its cancelled reservation does not block availability.

The application runs in a terminal and returns structured JSON output.

## Rebuild the database

Create a separate database from the schema and seed scripts:

```bash
python build_database.py --db restaurant_fresh.db
```

The builder refuses to overwrite an existing file. Choose another filename when repeating this step.

The seed data contains between 1 and 50 records per table, including:

- 50 menu items.
- 25 orders.
- 50 order lines.
- Confirmed, completed and cancelled reservations.
- Paid, open and cancelled orders.

## Try order and reservation entry

Create `restaurant_fresh.db` using the command above first. The following commands modify that separate database.

### Add an order

```bash
python app.py --db restaurant_fresh.db add-order --table 1 --shift 1 --at "2026-11-20 12:30:00" --item 11:2 --item 41:2
```

The application copies the current menu prices into the order lines. If an item is invalid or unavailable, the entire order is rolled back.

New orders start as `open` and are excluded from paid-sales reports.

### Add a reservation

```bash
python app.py --db restaurant_fresh.db reserve --customer 1 --table 4 --start "2026-11-20 18:00:00" --end "2026-11-20 20:00:00" --party 4
```

Repeating this reservation command demonstrates rejection of an overlapping booking.

## Tests and verification

Run the automated tests:

```bash
python -m unittest -v test_project
```

The suite contains **20 tests**, covering:

- Database integrity, foreign keys and seed-data counts.
- Employee duty assignments and overlapping shifts.
- Reservation overlaps, capacity and cancellation handling.
- Orders placed outside a shift or at the wrong branch.
- Invalid quantities, monetary values and duplicate order lines.
- Transaction rollback and historical price preservation.
- Revenue reconciliation and reporting-query execution.
- Read-only connections and protection against database overwrites.

Tests use temporary databases and leave `restaurant.db` unchanged.

Captured query results, application output and verification logs are available in [`evidence/`](evidence/).

To regenerate the evidence from the supplied database:

```bash
python capture_evidence.py
```

## Explore the SQL

The reporting queries demonstrate joins, aggregate functions, subqueries, `GROUP BY`, `HAVING` and `NOT EXISTS`.

| File | Contents |
|---|---|
| [`sql/01_schema.sql`](sql/01_schema.sql) | Tables, keys, constraints, indexes, triggers and view |
| [`sql/02_seed.sql`](sql/02_seed.sql) | Complete fictional demonstration data |
| [`sql/03_queries.sql`](sql/03_queries.sql) | Eleven reporting queries |

To inspect the database visually, open `restaurant.db` in **DB Browser for SQLite**, if installed. Use **Browse Data** for tables and **Execute SQL** for queries.

Enable foreign-key enforcement on each connection before making changes:

```sql
PRAGMA foreign_keys = ON;
```

Run the schema and seed scripts only on a new, empty database.

## Project files

| File or directory | Purpose |
|---|---|
| [`app.py`](app.py) | Python CLI with parameterized queries and transactional writes |
| [`build_database.py`](build_database.py) | Reproducible database creation |
| [`test_project.py`](test_project.py) | Automated behaviour and integrity tests |
| [`capture_evidence.py`](capture_evidence.py) | Query-result and test-evidence capture |
| [`restaurant.db`](restaurant.db) | Populated SQLite demonstration database |
| [`diagrams/`](diagrams/) | ER diagrams in PNG, PDF and editable Graphviz format |
| [`evidence/`](evidence/) | Executed query results and verification logs |
| [`Restaurant_Management_Report.pdf`](Restaurant_Management_Report.pdf) | Full design and implementation report |
| [`Restaurant_Management_Report.docx`](Restaurant_Management_Report.docx) | Editable report |
| [`WALKTHROUGH_EL.md`](WALKTHROUGH_EL.md) | Greek explanation and demonstration guide |

## Scope and implementation choices

- Monetary values are stored as integer euro cents.
- Reservations use half-open time intervals: consecutive bookings may meet at an endpoint.
- Each reservation covers one table, and each employee belongs to one branch.
- Menu prices are shared across branches.
- Timestamps represent local restaurant time without timezone conversion.
- Reporting commands open read-only connections; write commands use transactions.
- Foreign-key enforcement is enabled on every application connection.
  

Staff roles represent job duties. The application does not implement authenticated user accounts or production role authorization. SQLite access is controlled through filesystem permissions rather than SQL `GRANT` and `REVOKE`.

Payment processing, tax and refund accounting, payroll, inventory and a graphical interface are outside the project scope.

Developed with AI-assisted guidance and implementation support.

