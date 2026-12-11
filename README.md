# Banking & Financial Transaction Management System

A MySQL 8.0+ portfolio project that models core banking data and demonstrates relational database design, constraints, stored procedures, ACID transactions, views, indexes, and analytical SQL.

> **Educational project only:** This is a simulated banking database. It is not intended for real money, customer data, payment processing, or production banking use.

## Features

- Customer and branch records
- Savings and current accounts
- Account balances and account status
- Deposits, withdrawals, and account-to-account transfers
- Transaction ledger with timestamps
- Transaction-safe stored procedures using `START TRANSACTION`, `COMMIT`, `ROLLBACK`, and row locking
- Loan records and status tracking
- Reporting views for customer accounts, branches, and loans
- Analytical queries using joins, subqueries, CTEs, aggregation, and window functions
- Basic illustrative transaction-anomaly query
- Indexes and `EXPLAIN` examples

## Tech stack

- MySQL 8.0 or later
- MySQL Workbench (recommended) or MySQL command-line client
- SQL

## Repository structure

```text
Banking-Financial-Management-System/
├── database/
│   ├── 01_create_database.sql
│   ├── 02_create_tables.sql
│   ├── 03_insert_sample_data.sql
│   ├── 04_stored_procedures.sql
│   ├── 05_demo_transactions.sql
│   ├── 06_views_and_indexes.sql
│   └── 07_analytics_queries.sql
├── screenshots/
│   └── query_outputs/
├── .gitignore
├── LICENSE
└── README.md
```

## Database design

The schema contains five core tables:

| Table | Purpose |
|---|---|
| `Branches` | Bank branch details |
| `Customers` | Customer profiles |
| `Accounts` | Customer accounts, branch, balance, and status |
| `Transactions` | Deposit, withdrawal, and transfer ledger |
| `Loans` | Loan principal, rate, branch, and status |

### Relationships

- One customer can own multiple accounts.
- One branch can maintain multiple accounts.
- One account can appear in many transaction records as a source or destination.
- One customer can have multiple loans.
- One branch can manage multiple loans.

The `Accounts` and `Transactions` tables use InnoDB, foreign keys, and check constraints. Transaction procedures lock account rows while updating balances and write the corresponding ledger entry in the same database transaction.

## Setup

### Requirements

1. Install MySQL Server 8.0 or later.
2. Install MySQL Workbench, or use the MySQL command-line client.
3. Clone or download this repository.



## SQL concepts demonstrated

- DDL and DML
- Primary keys and foreign keys
- Unique, `NOT NULL`, and `CHECK` constraints
- `JOIN`, `GROUP BY`, `HAVING`, and `ORDER BY`
- Subqueries and `EXISTS` / `NOT EXISTS`
- Common Table Expressions (CTEs)
- Window functions (`RANK`)
- Stored procedures and error handlers
- Transactions, `COMMIT`, `ROLLBACK`, and `SELECT ... FOR UPDATE`
- Views and indexes
- Query-plan inspection using `EXPLAIN`

