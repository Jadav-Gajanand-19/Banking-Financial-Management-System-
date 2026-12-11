-- Reporting and analytics examples.
USE BankingSystem;

-- 1. Customer account details, highest balance first.
SELECT
    customer_id, customer_name, account_number,
    account_type, balance, account_status, branch_name
FROM CustomerAccountSummary
ORDER BY balance DESC;

-- 2. Top three customers by combined account balance.
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    SUM(a.balance) AS total_balance
FROM Customers AS c
JOIN Accounts AS a ON a.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_balance DESC
LIMIT 3;

-- 3. Customers who have never appeared in a transaction.
SELECT c.customer_id, c.first_name, c.last_name
FROM Customers AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM Accounts AS a
    JOIN Transactions AS t
      ON t.from_account_id = a.account_id
      OR t.to_account_id = a.account_id
    WHERE a.customer_id = c.customer_id
);

-- 4. Monthly transaction count and value.
SELECT
    YEAR(transaction_date) AS transaction_year,
    MONTH(transaction_date) AS transaction_month,
    COUNT(*) AS transaction_count,
    SUM(amount) AS recorded_transaction_value
FROM Transactions
GROUP BY YEAR(transaction_date), MONTH(transaction_date)
ORDER BY transaction_year, transaction_month;

-- 5. Transactions greater than Rs. 50,000.
SELECT transaction_id, transaction_type, amount, transaction_date
FROM Transactions
WHERE amount > 50000
ORDER BY amount DESC;

-- 6. Rank customers by total balance using a window function.
WITH CustomerBalances AS (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        SUM(a.balance) AS total_balance
    FROM Customers AS c
    JOIN Accounts AS a ON a.customer_id = c.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name
)
SELECT
    customer_id,
    customer_name,
    total_balance,
    RANK() OVER (ORDER BY total_balance DESC) AS balance_rank
FROM CustomerBalances;

-- 7. Approved loan totals by branch.
SELECT
    b.branch_name,
    COUNT(l.loan_id) AS approved_loan_count,
    SUM(l.principal) AS approved_principal_total
FROM Branches AS b
JOIN Loans AS l ON l.branch_id = b.branch_id
WHERE l.loan_status = 'APPROVED'
GROUP BY b.branch_id, b.branch_name
ORDER BY approved_principal_total DESC;

-- 8. Illustrative anomaly flag:
-- accounts with at least 3 individual ledger entries above Rs. 40,000
-- on a single calendar day. A transfer appears for both participants.
WITH AccountActivity AS (
    SELECT
        from_account_id AS account_id,
        amount,
        transaction_date
    FROM Transactions
    WHERE from_account_id IS NOT NULL

    UNION ALL

    SELECT
        to_account_id AS account_id,
        amount,
        transaction_date
    FROM Transactions
    WHERE to_account_id IS NOT NULL
)
SELECT
    account_id,
    DATE(transaction_date) AS activity_date,
    COUNT(*) AS qualifying_entry_count,
    SUM(amount) AS qualifying_entry_total
FROM AccountActivity
WHERE amount > 40000
GROUP BY account_id, DATE(transaction_date)
HAVING COUNT(*) >= 3
ORDER BY activity_date DESC, qualifying_entry_count DESC;

-- 9. Use the views.
SELECT * FROM BranchFinancialSummary;
SELECT * FROM ActiveLoanSummary;

-- 10. Inspect an execution plan.
EXPLAIN
SELECT transaction_id, amount, transaction_date
FROM Transactions
WHERE transaction_type = 'TRANSFER'
  AND transaction_date >= '2026-01-01';
