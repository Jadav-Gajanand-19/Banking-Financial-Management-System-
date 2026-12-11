-- Run after 01_create_database.sql
USE BankingSystem;

CREATE TABLE IF NOT EXISTS Branches (
    branch_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    phone VARCHAR(20) UNIQUE,
    date_registered DATE NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT chk_customer_email CHECK (email LIKE '%_@_%._%')
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS Accounts (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    account_number VARCHAR(20) NOT NULL UNIQUE,
    account_type ENUM('SAVINGS', 'CURRENT') NOT NULL,
    balance DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    status ENUM('ACTIVE', 'INACTIVE', 'BLOCKED') NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_accounts_customer
        FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    CONSTRAINT fk_accounts_branch
        FOREIGN KEY (branch_id) REFERENCES Branches(branch_id),
    CONSTRAINT chk_account_balance CHECK (balance >= 0),
    INDEX idx_accounts_customer (customer_id),
    INDEX idx_accounts_branch (branch_id)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS Transactions (
    transaction_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    from_account_id INT NULL,
    to_account_id INT NULL,
    transaction_type ENUM('DEPOSIT', 'WITHDRAWAL', 'TRANSFER') NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    description VARCHAR(255),
    transaction_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_transactions_from_account
        FOREIGN KEY (from_account_id) REFERENCES Accounts(account_id),
    CONSTRAINT fk_transactions_to_account
        FOREIGN KEY (to_account_id) REFERENCES Accounts(account_id),
    CONSTRAINT chk_transaction_amount CHECK (amount > 0),
    CONSTRAINT chk_transaction_accounts CHECK (
        from_account_id IS NULL
        OR to_account_id IS NULL
        OR from_account_id <> to_account_id
    ),
    CONSTRAINT chk_transaction_direction CHECK (
        (transaction_type = 'DEPOSIT'
            AND from_account_id IS NULL AND to_account_id IS NOT NULL)
        OR
        (transaction_type = 'WITHDRAWAL'
            AND from_account_id IS NOT NULL AND to_account_id IS NULL)
        OR
        (transaction_type = 'TRANSFER'
            AND from_account_id IS NOT NULL AND to_account_id IS NOT NULL)
    ),
    INDEX idx_transactions_date (transaction_date),
    INDEX idx_transactions_from (from_account_id),
    INDEX idx_transactions_to (to_account_id)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS Loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    principal DECIMAL(15,2) NOT NULL,
    interest_rate DECIMAL(5,2) NOT NULL,
    loan_status ENUM('PENDING', 'APPROVED', 'REJECTED', 'CLOSED')
        NOT NULL DEFAULT 'PENDING',
    loan_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT fk_loans_customer
        FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    CONSTRAINT fk_loans_branch
        FOREIGN KEY (branch_id) REFERENCES Branches(branch_id),
    CONSTRAINT chk_loan_principal CHECK (principal > 0),
    CONSTRAINT chk_loan_interest CHECK (interest_rate >= 0),
    INDEX idx_loans_customer (customer_id),
    INDEX idx_loans_branch_status (branch_id, loan_status)
) ENGINE = InnoDB;
