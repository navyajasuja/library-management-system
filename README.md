# Library Management System

A database management project built using Oracle SQL and PL/SQL to manage books, library members, book issues, returns, and overdue fines.

## Features

- Add, update, delete, and view book records.
- Register, update, and remove library members.
- Issue books and record due dates.
- Process book returns and calculate overdue fines.
- Use sequences to generate IDs.
- Use stored procedures for library operations.
- Use a function to calculate fines.
- Use cursors to display books and generate reports.
- Use triggers to prevent deletion of books or members with unreturned books.
- Use a PL/SQL package for issued-book and member-activity reports.
- Include exception handling for database operations.

## Database Tables

- `Books` — stores book details and copy availability.
- `Members` — stores library member details.
- `Issued_Books` — stores issue, due, and return information.
- `Fines` — stores fines associated with issued books.

## PL/SQL Objects

- Sequences: `seq_book`, `seq_member`, `seq_issue`, `seq_fine`
- Procedures: book and member management, issue and return operations, and book viewing.
- Function: `Calculate_Fine`
- Triggers: `trg_block_book_delete`, `trg_block_member_delete`
- Package: `Library_Reports`

## Technologies

- Oracle SQL
- PL/SQL

## How to Run

1. Open Oracle SQL Developer and connect to your Oracle database.
2. Open `sql/library_management.sql`.
3. Run the script using **Run Script (F5)**.
4. Check the Script Output panel for `DBMS_OUTPUT` messages.

The script creates the tables and PL/SQL objects, then executes sample operations. Run it in a fresh schema to avoid object-already-exists errors and duplicate sample data.

## Project Structure

```text
library-management-system-dbms/
├── README.md
└── sql/
    └── library_management.sql
```

## Author

Navya Jasuja
