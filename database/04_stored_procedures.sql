-- Run after 03_insert_sample_data.sql.
USE BankingSystem;

DROP PROCEDURE IF EXISTS DepositMoney;
DROP PROCEDURE IF EXISTS WithdrawMoney;
DROP PROCEDURE IF EXISTS TransferMoney;

DELIMITER //

CREATE PROCEDURE DepositMoney(
    IN p_account_id INT,
    IN p_amount DECIMAL(15,2)
)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Deposit amount must be greater than zero';
    END IF;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_count
    FROM Accounts
    WHERE account_id = p_account_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Account does not exist';
    END IF;

    SELECT status INTO v_status
    FROM Accounts
    WHERE account_id = p_account_id
    FOR UPDATE;

    IF v_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Account is not active';
    END IF;

    UPDATE Accounts
    SET balance = balance + p_amount
    WHERE account_id = p_account_id;

    INSERT INTO Transactions
        (from_account_id, to_account_id, transaction_type, amount, description)
    VALUES
        (NULL, p_account_id, 'DEPOSIT', p_amount, 'Cash deposit');

    COMMIT;
END//


CREATE PROCEDURE WithdrawMoney(
    IN p_account_id INT,
    IN p_amount DECIMAL(15,2)
)
BEGIN
    DECLARE v_balance DECIMAL(15,2);
    DECLARE v_status VARCHAR(20);
    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Withdrawal amount must be greater than zero';
    END IF;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_count
    FROM Accounts
    WHERE account_id = p_account_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Account does not exist';
    END IF;

    SELECT balance, status
    INTO v_balance, v_status
    FROM Accounts
    WHERE account_id = p_account_id
    FOR UPDATE;

    IF v_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Account is not active';
    END IF;

    IF v_balance < p_amount THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient account balance';
    END IF;

    UPDATE Accounts
    SET balance = balance - p_amount
    WHERE account_id = p_account_id;

    INSERT INTO Transactions
        (from_account_id, to_account_id, transaction_type, amount, description)
    VALUES
        (p_account_id, NULL, 'WITHDRAWAL', p_amount, 'Cash withdrawal');

    COMMIT;
END//


CREATE PROCEDURE TransferMoney(
    IN p_from_account INT,
    IN p_to_account INT,
    IN p_amount DECIMAL(15,2)
)
BEGIN
    DECLARE v_from_balance DECIMAL(15,2);
    DECLARE v_from_status VARCHAR(20);
    DECLARE v_to_status VARCHAR(20);
    DECLARE v_lock_status VARCHAR(20);
    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Transfer amount must be greater than zero';
    END IF;

    IF p_from_account = p_to_account THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Source and destination accounts must differ';
    END IF;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_count
    FROM Accounts
    WHERE account_id IN (p_from_account, p_to_account);

    IF v_count <> 2 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Source or destination account does not exist';
    END IF;

    -- Acquire row locks in ascending account_id order to reduce deadlocks.
    IF p_from_account < p_to_account THEN
        SELECT status INTO v_lock_status
        FROM Accounts WHERE account_id = p_from_account FOR UPDATE;

        SELECT status INTO v_lock_status
        FROM Accounts WHERE account_id = p_to_account FOR UPDATE;
    ELSE
        SELECT status INTO v_lock_status
        FROM Accounts WHERE account_id = p_to_account FOR UPDATE;

        SELECT status INTO v_lock_status
        FROM Accounts WHERE account_id = p_from_account FOR UPDATE;
    END IF;

    SELECT balance, status
    INTO v_from_balance, v_from_status
    FROM Accounts
    WHERE account_id = p_from_account;

    SELECT status INTO v_to_status
    FROM Accounts
    WHERE account_id = p_to_account;

    IF v_from_status <> 'ACTIVE' OR v_to_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Both accounts must be active';
    END IF;

    IF v_from_balance < p_amount THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient balance';
    END IF;

    UPDATE Accounts
    SET balance = balance - p_amount
    WHERE account_id = p_from_account;

    UPDATE Accounts
    SET balance = balance + p_amount
    WHERE account_id = p_to_account;

    INSERT INTO Transactions
        (from_account_id, to_account_id, transaction_type, amount, description)
    VALUES
        (p_from_account, p_to_account, 'TRANSFER', p_amount, 'Account-to-account transfer');

    COMMIT;
END//

DELIMITER ;
