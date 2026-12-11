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

### Run scripts in order

Open each SQL file in MySQL Workbench and execute it in this order:

1. `database/01_create_database.sql`
2. `database/02_create_tables.sql`
3. `database/03_insert_sample_data.sql`
4. `database/04_stored_procedures.sql`
5. `database/05_demo_transactions.sql` (optional; run only once for the included sample dataset)
6. `database/06_views_and_indexes.sql`
7. `database/07_analytics_queries.sql`

The first four scripts create and populate the schema and create the transaction procedures. The demo script calls the procedures to generate sample ledger activity and update account balances. The views/indexes and analytics scripts can then be run.

> **Important:** The sample-data script is designed for a fresh schema. Re-running it will attempt to insert duplicate unique values. The demo transaction script changes balances; do not run it repeatedly unless you intentionally want additional sample transactions.

### Command-line alternative

From the repository root, run:

```bash
mysql -u YOUR_USERNAME -p < database/01_create_database.sql
mysql -u YOUR_USERNAME -p BankingSystem < database/02_create_tables.sql
mysql -u YOUR_USERNAME -p BankingSystem < database/03_insert_sample_data.sql
mysql -u YOUR_USERNAME -p BankingSystem < database/04_stored_procedures.sql
mysql -u YOUR_USERNAME -p BankingSystem < database/05_demo_transactions.sql
mysql -u YOUR_USERNAME -p BankingSystem < database/06_views_and_indexes.sql
mysql -u YOUR_USERNAME -p BankingSystem < database/07_analytics_queries.sql
```

Replace `YOUR_USERNAME` with your local MySQL username. Omit step 5 if you do not want the demonstration transactions.

## Stored procedure examples

```sql
-- Deposit Rs. 10,000 into account_id 1
CALL DepositMoney(1, 10000.00);

-- Withdraw Rs. 5,000 from account_id 2
CALL WithdrawMoney(2, 5000.00);

-- Transfer Rs. 15,000 from account_id 1 to account_id 3
CALL TransferMoney(1, 3, 15000.00);
```

The procedures validate positive amounts, account existence, active status, and available balance. Transfers lock both account rows in ascending account-ID order to reduce deadlock risk. If a SQL exception occurs, the handler rolls back the procedure's transaction and re-raises the error.

## Example analytical questions

The analytics script includes queries to answer questions such as:

1. Which customers have the highest account balances?
2. Which customers have never appeared in a transaction?
3. What is the monthly transaction count and recorded transaction value?
4. Which individual transactions exceed a chosen amount?
5. How do customers rank by combined account balance?
6. Which branches have the largest approved loan portfolios?
7. Which accounts show repeated high-value ledger entries on the same day?

The anomaly query is a simple demonstration rule, not a validated fraud-detection model. A transfer is represented once in the transaction table but appears in activity for both the source and destination accounts in that query.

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

## Limitations and possible extensions

This is a learning project, not a production banking platform. Potential improvements include:

- Add authentication and role-based permissions.
- Add an immutable audit trail and reversal workflow.
- Add idempotency keys to protect against duplicate requests.
- Add scheduled loan repayment and interest calculations.
- Add automated tests for insufficient funds, blocked accounts, invalid amounts, and concurrent transfers.
- Connect a Java, Python, or web application to the database.
- Build a Power BI dashboard for financial reporting.

## Screenshots

Add your own MySQL Workbench screenshots to `screenshots/query_outputs/` after running the scripts. Useful screenshots include the schema/ER diagram, successful procedure calls, account balances before and after a transfer, and analytical query results.

## License

Distributed under the MIT License. See [LICENSE](LICENSE).
