-- Optional demonstration data.
-- Run once after 04_stored_procedures.sql on the sample database.
-- These procedure calls update balances and create matching ledger entries.

USE BankingSystem;

CALL DepositMoney(1, 10000.00);
CALL WithdrawMoney(2, 5000.00);
CALL TransferMoney(1, 3, 15000.00);
CALL DepositMoney(5, 2500.00);
CALL TransferMoney(3, 4, 7500.00);

-- Expected balances after these calls:
-- ACC1001: 45,000.00
-- ACC1002: 70,000.00
-- ACC1003: 107,500.00
-- ACC1004: 32,500.00
-- ACC1005: 152,500.00
