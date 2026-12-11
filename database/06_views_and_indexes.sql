-- Run after 02_create_tables.sql.
USE BankingSystem;

CREATE OR REPLACE VIEW CustomerAccountSummary AS
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    a.account_id,
    a.account_number,
    a.account_type,
    a.balance,
    a.status AS account_status,
    b.branch_name,
    b.city AS branch_city
FROM Customers AS c
JOIN Accounts AS a ON a.customer_id = c.customer_id
JOIN Branches AS b ON b.branch_id = a.branch_id;

CREATE OR REPLACE VIEW BranchFinancialSummary AS
SELECT
    b.branch_id,
    b.branch_name,
    b.city,
    COUNT(a.account_id) AS total_accounts,
    COALESCE(SUM(a.balance), 0.00) AS total_account_balance
FROM Branches AS b
LEFT JOIN Accounts AS a ON a.branch_id = b.branch_id
GROUP BY b.branch_id, b.branch_name, b.city;

CREATE OR REPLACE VIEW ActiveLoanSummary AS
SELECT
    l.loan_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    b.branch_name,
    l.principal,
    l.interest_rate,
    l.loan_status,
    l.loan_date
FROM Loans AS l
JOIN Customers AS c ON c.customer_id = l.customer_id
JOIN Branches AS b ON b.branch_id = l.branch_id
WHERE l.loan_status IN ('PENDING', 'APPROVED');

-- Additional indexes for common filtering and reporting.
-- Unique and foreign-key indexes already created in 02_create_tables.sql.
CREATE INDEX idx_customers_registration
    ON Customers(date_registered);

CREATE INDEX idx_transactions_type_date
    ON Transactions(transaction_type, transaction_date);

CREATE INDEX idx_accounts_status_type
    ON Accounts(status, account_type);
