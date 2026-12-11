-- Run after 02_create_tables.sql.
-- This script is intended for a fresh/empty schema.
USE BankingSystem;

INSERT INTO Branches (branch_name, city) VALUES
('Hyderabad Main Branch', 'Hyderabad'),
('Bangalore Central Branch', 'Bangalore'),
('Chennai City Branch', 'Chennai');

INSERT INTO Customers (first_name, last_name, email, phone) VALUES
('Rahul', 'Sharma', 'rahul.sharma@example.com', '9000000001'),
('Priya', 'Reddy', 'priya.reddy@example.com', '9000000002'),
('Arjun', 'Kumar', 'arjun.kumar@example.com', '9000000003'),
('Sneha', 'Patel', 'sneha.patel@example.com', '9000000004'),
('Vikram', 'Rao', 'vikram.rao@example.com', '9000000005'),
('Ananya', 'Iyer', 'ananya.iyer@example.com', '9000000006'),
('Kiran', 'Mehta', 'kiran.mehta@example.com', '9000000007');

INSERT INTO Accounts
(customer_id, branch_id, account_number, account_type, balance, status) VALUES
(1, 1, 'ACC1001', 'SAVINGS', 50000.00, 'ACTIVE'),
(2, 1, 'ACC1002', 'SAVINGS', 75000.00, 'ACTIVE'),
(3, 2, 'ACC1003', 'CURRENT', 100000.00, 'ACTIVE'),
(4, 3, 'ACC1004', 'SAVINGS', 25000.00, 'ACTIVE'),
(5, 2, 'ACC1005', 'CURRENT', 150000.00, 'ACTIVE'),
(6, 1, 'ACC1006', 'SAVINGS', 12000.00, 'INACTIVE'),
(7, 3, 'ACC1007', 'SAVINGS', 8000.00, 'BLOCKED');

INSERT INTO Loans
(customer_id, branch_id, principal, interest_rate, loan_status) VALUES
(1, 1, 200000.00, 8.50, 'APPROVED'),
(2, 1, 500000.00, 9.00, 'PENDING'),
(3, 2, 300000.00, 8.00, 'APPROVED'),
(4, 3, 100000.00, 10.00, 'REJECTED'),
(5, 2, 750000.00, 7.50, 'APPROVED'),
(6, 1, 150000.00, 9.25, 'PENDING');
