-- CREATE DATABASE
CREATE DATABASE BankBalanceDB

USE BankBalanceDB

CREATE TABLE Account(AccountID INT PRIMARY KEY,
CustomerName VARCHAR(100) NOT NULL,
AccountType VARCHAR(20) NOT NULL,
Balance DECIMAL(12,2) NOT NULL,
CHECK (AccountType IN ('Savings', 'Current'))
)

CREATE TABLE AccountTransaction(
TransactionID INT IDENTITY(1,1) PRIMARY KEY,
AccountID INT NOT NULL,
TransactionType VARCHAR(20) NOT NULL,
Amount DECIMAL(12,2) NOT NULL,
TransactionDate DATETIME DEFAULT GETDATE(),
FOREIGN KEY (AccountID) REFERENCES Account(AccountID),
CHECK (TransactionType IN ('Deposit', 'Withdrawal')),
CHECK (Amount > 0)
)

CREATE TABLE TransactionAudit(
AuditID INT IDENTITY(1,1) PRIMARY KEY,
TransactionID INT,
AccountID INT,
TransactionType VARCHAR(20),
Amount DECIMAL(12,2),
TransactionDate DATETIME,    
AuditAction VARCHAR(10),
AuditDate DATETIME DEFAULT GETDATE(),
AuditUser VARCHAR(100) DEFAULT SUSER_NAME()
)

INSERT INTO Account (AccountID, CustomerName, AccountType, Balance)
VALUES
(101, 'Arun',   'Savings',  5000.00),
(102, 'Priya',  'Savings',  3000.00),
(103, 'Karthik','Savings',  1000.00),
(104, 'Divya',  'Current',  7000.00),
(105, 'Rahul',  'Savings',  2000.00)

INSERT INTO AccountTransaction
(AccountID, TransactionType, Amount)
VALUES
(101, 'Deposit',    1000.00),
(102, 'Withdrawal',  500.00),
(103, 'Deposit',     200.00),
(104, 'Withdrawal', 1000.00),
(105, 'Deposit',     500.00)

SELECT * FROM Account
SELECT * FROM AccountTransaction
SELECT * FROM TransactionAudit

ALTER TABLE TransactionAudit
ADD
    OldTransactionType VARCHAR(20),
    OldAmount DECIMAL(12,2),
    OldTransactionDate DATETIME;

-- AFTER INSERT TRIGGER
CREATE TRIGGER trg_Transaction_Insert
ON AccountTransaction
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO TransactionAudit(TransactionID,AccountID,TransactionType,Amount,TransactionDate,AuditAction)
    SELECT
        TransactionID,
        AccountID,
        TransactionType,
        Amount,
        TransactionDate,
        'INSERT'
    FROM inserted;
END;


-- AFTER UPDATE TRIGGER
CREATE TRIGGER trg_Transaction_Update
ON AccountTransaction
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO TransactionAudit(TransactionID,AccountID,TransactionType,Amount,TransactionDate,OldTransactionType,OldAmount,OldTransactionDate,AuditAction)
    SELECT
        I.TransactionID,
        I.AccountID,
        I.TransactionType,
        I.Amount,
        I.TransactionDate,
        D.TransactionType,
        D.Amount,
        D.TransactionDate,
        'UPDATE'
    FROM inserted I
    INNER JOIN deleted D
        ON I.TransactionID = D.TransactionID;
END;



-- AFTER DELETE TRIGGER
CREATE TRIGGER trg_Transaction_Delete
ON AccountTransaction
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO TransactionAudit(TransactionID,AccountID,TransactionType,Amount,TransactionDate,AuditAction)
    SELECT
        TransactionID,
        AccountID,
        TransactionType,
        Amount,
        TransactionDate,
        'DELETE'
    FROM deleted;
END;


-- DISPLAY AUDIT RECORDS
SELECT * FROM TransactionAudit;



-- QUERY 2
-- CREATE VIEW OF ACCOUNTS

CREATE VIEW vw_Accounts
AS
SELECT
    AccountID,
    CustomerName,
    AccountType,
    Balance
FROM Account;
GO


-- CREATE INSTEAD OF UPDATE TRIGGER
CREATE TRIGGER trg_PreventNegativeSavings
ON vw_Accounts
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    -- Check for negative savings balance
    IF EXISTS
    (
        SELECT 1
        FROM inserted
        WHERE AccountType = 'Savings'
          AND Balance < 0
    )
    BEGIN
        THROW 50010,
        'Savings account balance cannot be negative.',
        1;
    END

    -- Update account details when validation succeeds
    UPDATE A
    SET
        A.CustomerName = I.CustomerName,
        A.AccountType = I.AccountType,
        A.Balance = I.Balance
    FROM Account A
    INNER JOIN inserted I
        ON A.AccountID = I.AccountID;
END;


-- EXECUTE THE VIEW
SELECT * FROM vw_Accounts;



-- QUERY 3
-- BATCH UPDATE OF FIVE ACCOUNTS
UPDATE vw_Accounts
SET Balance =
    CASE AccountID
        WHEN 101 THEN 4500.00
        WHEN 102 THEN 2500.00
        WHEN 103 THEN -100.00
        WHEN 104 THEN 6500.00
        WHEN 105 THEN 1800.00
    END
WHERE AccountID IN (101, 102, 103, 104, 105);


-- CHECK ACCOUNT BALANCES
SELECT * FROM Account;


-- QUERY 4
-- NESTED TRIGGERS
-- CREATE AUDIT TABLE FOR ACCOUNT BALANCE CHANGES
CREATE TABLE AccountBalanceAudit
(
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    AccountID INT,
    OldBalance DECIMAL(12,2),
    NewBalance DECIMAL(12,2),
    AuditDate DATETIME DEFAULT GETDATE()
);


-- CREATE LOG TABLE
CREATE TABLE TriggerExecutionLog
(
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    Message VARCHAR(200),
    LogDate DATETIME DEFAULT GETDATE()
);


-- FIRST TRIGGER
-- ACCOUNT UPDATE ACTIVATES THIS TRIGGER
CREATE TRIGGER trg_Account_UpdateAudit
ON Account
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO AccountBalanceAudit
    (AccountID, OldBalance, NewBalance)
    SELECT
        D.AccountID,
        D.Balance,
        I.Balance
    FROM deleted D
    INNER JOIN inserted I
        ON D.AccountID = I.AccountID
    WHERE D.Balance <> I.Balance;
END;


-- SECOND TRIGGER
-- INSERT INTO AUDIT TABLE ACTIVATES THIS TRIGGER
CREATE TRIGGER trg_Audit_Nested
ON AccountBalanceAudit
AFTER INSERT
AS
BEGIN

    SET NOCOUNT ON;

    INSERT INTO TriggerExecutionLog(Message)
    SELECT
        'Nested trigger executed for Account ID: '
        + CAST(AccountID AS VARCHAR(10))
    FROM inserted;
END;

-- TEST NESTED TRIGGER
UPDATE Account
SET Balance = Balance + 100
WHERE AccountID = 101;


-- CHECK NESTED TRIGGER RESULTS
SELECT * FROM AccountBalanceAudit;
SELECT * FROM TriggerExecutionLog;



-- RECURSIVE TRIGGER DEMONSTRATION
-- ENABLE RECURSIVE TRIGGERS
ALTER DATABASE BankBalanceDB
SET RECURSIVE_TRIGGERS ON;
GO


-- CREATE RECURSIVE TRIGGER WITH LOOP PREVENTION
CREATE TRIGGER trg_Account_Recursive
ON Account
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    -- Prevent unlimited recursion
    IF TRIGGER_NESTLEVEL() < 2
    BEGIN

        UPDATE A
        SET CustomerName = A.CustomerName
        FROM Account A
        INNER JOIN inserted I
            ON A.AccountID = I.AccountID;
    END
END;



-- TEST RECURSIVE TRIGGER
UPDATE Account
SET Balance = Balance + 50
WHERE AccountID = 102;


-- CHECK ACCOUNT RECORDS
SELECT * FROM Account;


-- DISABLE RECURSIVE TRIGGERS AFTER TESTING
ALTER DATABASE BankBalanceDB
SET RECURSIVE_TRIGGERS OFF;



-- QUERY 5
-- DYNAMIC SQL SEARCH PROCEDURE
-- USING SP_EXECUTESQL WITH PARAMETERS
CREATE PROCEDURE sp_SearchAccount
    @AccountID INT = NULL,
    @CustomerName VARCHAR(100) = NULL,
    @AccountType VARCHAR(20) = NULL,
    @MinBalance DECIMAL(12,2) = NULL,
    @MaxBalance DECIMAL(12,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @SQL NVARCHAR(MAX);
    SET @SQL =
    'SELECT
        AccountID,
        CustomerName,
        AccountType,
        Balance
     FROM Account
     WHERE 1 = 1';

    -- ACCOUNT ID FILTER
    IF @AccountID IS NOT NULL
        SET @SQL = @SQL + ' AND AccountID = @AccountID';

    -- CUSTOMER NAME FILTER
    IF @CustomerName IS NOT NULL
        SET @SQL = @SQL +
        ' AND CustomerName LIKE ''%'' + @CustomerName + ''%''';

    -- ACCOUNT TYPE FILTER
    IF @AccountType IS NOT NULL
        SET @SQL = @SQL + ' AND AccountType = @AccountType';

    -- MINIMUM BALANCE FILTER
    IF @MinBalance IS NOT NULL
        SET @SQL = @SQL + ' AND Balance >= @MinBalance';

    -- MAXIMUM BALANCE FILTER
    IF @MaxBalance IS NOT NULL
        SET @SQL = @SQL + ' AND Balance <= @MaxBalance';

    -- EXECUTE DYNAMIC SQL
    EXEC sp_executesql
        @SQL,
        N'@AccountID INT,
          @CustomerName VARCHAR(100),
          @AccountType VARCHAR(20),
          @MinBalance DECIMAL(12,2),
          @MaxBalance DECIMAL(12,2)',
        @AccountID = @AccountID,
        @CustomerName = @CustomerName,
        @AccountType = @AccountType,
        @MinBalance = @MinBalance,
        @MaxBalance = @MaxBalance;
END;


-- EXECUTE PROCEDURE
-- SEARCH BY ACCOUNT ID
EXEC sp_SearchAccount
    @AccountID = 101;


-- SEARCH BY CUSTOMER NAME
EXEC sp_SearchAccount
    @CustomerName = 'Arun';


-- SEARCH BY ACCOUNT TYPE
EXEC sp_SearchAccount
    @AccountType = 'Savings';


-- SEARCH BY MINIMUM BALANCE
EXEC sp_SearchAccount
    @MinBalance = 2000;


-- SEARCH USING MULTIPLE CONDITIONS
EXEC sp_SearchAccount
    @AccountType = 'Savings',
    @MinBalance = 1000,
    @MaxBalance = 5000;


-- DISPLAY ALL ACCOUNTS
EXEC sp_SearchAccount;