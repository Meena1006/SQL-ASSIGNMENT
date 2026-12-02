

CREATE DATABASE Assignment8DB;
GO

USE Assignment8DB;
GO

CREATE TABLE Accounts
(
    AccountID INT PRIMARY KEY,
    AccountHolder VARCHAR(50),
    Balance DECIMAL(12,2),
    AccountStatus VARCHAR(20)
);
GO

CREATE TABLE AccountTransactions
(
    TransactionID INT IDENTITY(1,1) PRIMARY KEY,
    AccountID INT,
    TransactionDate DATETIME2 DEFAULT SYSDATETIME(),
    TransactionType VARCHAR(20),
    Amount DECIMAL(12,2),
    Description VARCHAR(100),
    BalanceAfter DECIMAL(12,2),

    FOREIGN KEY (AccountID) REFERENCES Accounts(AccountID)
);
GO

INSERT INTO Accounts VALUES
(101, 'Arun', 10000, 'Active'),
(102, 'Priya', 5000, 'Active'),
(103, 'Rahul', 8000, 'Inactive');

INSERT INTO AccountTransactions
    (AccountID, TransactionType, Amount, Description, BalanceAfter)
VALUES
(101, 'Credit', 10000, 'Opening balance', 10000),
(102, 'Credit', 5000, 'Opening balance', 5000),
(103, 'Credit', 8000, 'Opening balance', 8000),
(101, 'Debit', -200, 'ATM withdrawal', 9800),
(101, 'Credit', 500, 'Cash deposit', 10300),
(102, 'Debit', -100, 'Shopping', 4900),
(102, 'Credit', 200, 'Refund', 5100),
(101, 'Debit', -300, 'Online payment', 10000),
(102, 'Debit', -100, 'Bill payment', 5000),
(103, 'Debit', -500, 'Purchase', 7500);
GO
-- 1.
--Write the transfer script with BEGIN TRAN, COMMIT and ROLLBACK using TRY...CATCH and THROW; 
--validate the balance and the account status before debiting.

select * from Accounts;
select * from AccountTransactions;
DECLARE
    @FromAccount INT = 101,
    @ToAccount INT = 102,
    @Amount DECIMAL(12,2) = 1000,
    @FromBalance DECIMAL(12,2),
    @ToStatus VARCHAR(20);

BEGIN TRY
    BEGIN TRANSACTION;

    -- Read and lock the sender account
    SELECT
        @FromBalance = Balance
    FROM Accounts 
    WHERE AccountID = @FromAccount
      AND AccountStatus = 'Active';

    -- Validate sender
    IF @FromBalance IS NULL
        THROW 50001, 'Sender account is invalid or inactive.', 1;

    IF @Amount <= 0
        THROW 50002, 'Transfer amount must be greater than zero.', 1;

    IF @FromBalance < @Amount
        THROW 50003, 'Insufficient account balance.', 1;

    -- Validate receiver
    SELECT @ToStatus = AccountStatus
    FROM Accounts 
    WHERE AccountID = @ToAccount;

    IF @ToStatus IS NULL OR @ToStatus <> 'Active'
        THROW 50004, 'Receiver account is invalid or inactive.', 1;

    IF @FromAccount = @ToAccount
        THROW 50005, 'Sender and receiver cannot be the same.', 1;

    -- Debit sender
    UPDATE Accounts
    SET Balance = Balance - @Amount
    WHERE AccountID = @FromAccount;

    -- Credit receiver
    UPDATE Accounts
    SET Balance = Balance + @Amount
    WHERE AccountID = @ToAccount;

    -- Record both transactions
    INSERT INTO AccountTransactions
        (AccountID, TransactionType, Amount, Description, BalanceAfter)
    SELECT AccountID, 'Debit', -@Amount,
           'Money transferred', Balance
    FROM Accounts
    WHERE AccountID = @FromAccount;

    INSERT INTO AccountTransactions
        (AccountID, TransactionType, Amount, Description, BalanceAfter)
    SELECT AccountID, 'Credit', @Amount,
           'Money received', Balance
    FROM Accounts
    WHERE AccountID = @ToAccount;

    COMMIT TRANSACTION;

    PRINT 'Transfer completed successfully.';
END TRY

BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    PRINT 'Transfer failed. Transaction rolled back.';
    THROW;
END CATCH;
GO

/* Question 2
Force a failure after the debit and show that the rollback leaves balances unchanged; use XACT_STATE() in the CATCH block.*/

-- Save balances before testing
SELECT * FROM Accounts;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Debit sender
    UPDATE Accounts
    SET Balance = Balance - 500
    WHERE AccountID = 101;

    PRINT 'Debit completed.';

    -- Force an error before crediting receiver
    THROW 50010, 'Forcing a error after debit.', 1;

    -- This statement will not execute
    UPDATE Accounts
    SET Balance = Balance + 500
    WHERE AccountID = 102;

    COMMIT TRANSACTION;
END TRY

BEGIN CATCH
    /*
     reports the user transaction state
    XACT_STATE() = 1: transaction is active and committable.
    XACT_STATE() = -1: transaction is uncommittable; full rollback is required.
    XACT_STATE() = 0: no active transaction.
    */
    IF XACT_STATE() <> 0
    BEGIN
        PRINT 'Transaction cannot be committed. Rolling back.';
        ROLLBACK TRANSACTION;
    END

    PRINT 'Rollback completed.';
END CATCH;
GO

/*
3.	Use SAVE TRANSACTION to roll back only the fee posting and retain the transfer.
*/

BEGIN TRY
    BEGIN TRANSACTION;

    -- Transfer 200 from account 101 to account 102
    UPDATE Accounts
    SET Balance = Balance - 200
    WHERE AccountID = 101;

    UPDATE Accounts
    SET Balance = Balance + 200
    WHERE AccountID = 102;

    -- Record transfer
    INSERT INTO AccountTransactions
        (AccountID, TransactionType, Amount, Description, BalanceAfter)
    SELECT AccountID, 'Debit', -200,
           'Transfer to account 102', Balance
    FROM Accounts
    WHERE AccountID = 101;

    INSERT INTO AccountTransactions
        (AccountID, TransactionType, Amount, Description, BalanceAfter)
    SELECT AccountID, 'Credit', 200,
           'Transfer from account 101', Balance
    FROM Accounts
    WHERE AccountID = 102;

    -- Create savepoint after successful transfer
    SAVE TRANSACTION TransferCompleted;

    BEGIN TRY
        -- Try to deduct a fee of 25
        UPDATE Accounts
        SET Balance = Balance - 25
        WHERE AccountID = 101;

        INSERT INTO AccountTransactions
            (AccountID, TransactionType, Amount, Description, BalanceAfter)
        SELECT AccountID, 'Fee', -25,
               'Transfer fee', Balance
        FROM Accounts
        WHERE AccountID = 101;

        -- Force fee posting failure
        THROW 50020, 'Fee posting failed.', 1;
    END TRY

    BEGIN CATCH
        PRINT 'Fee failed. Rolling back only fee posting.';

        IF XACT_STATE() = 1
            ROLLBACK TRANSACTION TransferCompleted;
        ELSE
            THROW;
    END CATCH;

    -- Transfer is retained
    COMMIT TRANSACTION;

    PRINT 'Transfer committed. Fee rolled back.';
END TRY

BEGIN CATCH
    IF XACT_STATE() <> 0 --if transaction is not committed properly and still active or transaction is uncommittable; full rollback is required.
        ROLLBACK TRANSACTION;

    PRINT 'Transfer failed.';
    THROW;
END CATCH;
GO


/* Question 4
Demonstrate a deadlock using two sessions that update two accounts in opposite order; 
read the deadlock graph and fix it with a consistent lock order.
*/


-- SESSION 1
USE Assignment8DB;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    -- Lock account 101
    UPDATE Accounts
    SET Balance = Balance + 10
    WHERE AccountID = 101;

    WAITFOR DELAY '00:00:10';

    -- Now request account 102
    UPDATE Accounts
    SET Balance = Balance + 10
    WHERE AccountID = 102;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    PRINT 'Session 1: Deadlock or error occurred.';
    THROW;
END CATCH;
GO

/*
Session 1 locks account 101 and waits for account 102.
Session 2 locks account 102 and waits for account 101.
Both transactions wait for each other.
SQL Server detects the deadlock and rolls back one transaction (error 1205).
The other transaction can then continue.
*/

-- SESSION 2
USE Assignment8DB;
GO

BEGIN TRY
    BEGIN TRANSACTION;
    -- Lock account 102
    UPDATE Accounts
    SET Balance = Balance + 20
    WHERE AccountID = 102;

    WAITFOR DELAY '00:00:10'

    -- Now request account 101
    UPDATE Accounts
    SET Balance = Balance + 20
    WHERE AccountID = 101;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    PRINT 'Session 2: Deadlock or error occurred.';
    THROW;
END CATCH;
GO


/*
OUTPUT:
Session 2: Deadlock or error occurred. 
Msg 1205, Level 13, State 51, Line 16
Transaction (Process ID 76) was deadlocked on lock resources with another process and has been chosen as the deadlock victim. Rerun the transaction.
*/



-- 5.	Create a covering index for the 'account statement by date' query using INCLUDE columns 
--and compare the logical reads before and after.


USE Assignment8DB;
GO

-- Remove the index if it already exists
DROP INDEX IF EXISTS IX_AccountTransactions_Statement
ON AccountTransactions;
GO

-- Show logical reads in the Messages tab
SET STATISTICS IO ON;

SELECT
    TransactionDate,
    TransactionType,
    Description,
    Amount,
    BalanceAfter
FROM AccountTransactions
WHERE AccountID = 101
  AND TransactionDate >= '2026-01-01'
  AND TransactionDate < '2027-01-01'
ORDER BY TransactionDate;

SET STATISTICS IO OFF;
GO


