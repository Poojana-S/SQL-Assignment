-- QUESTION 2
--Create the tables with appropriate data types (DECIMAL for money), 
-- constraints and cascading rules; store KYC details in a column of the native JSON type and validate it with ISJSON

-- CREATE DATABASE
CREATE DATABASE BankDB;


-- CREATE CUSTOMER TABLE
CREATE TABLE Customers(
CustomerID INT PRIMARY KEY,
CustomerName VARCHAR(100) NOT NULL,
City VARCHAR(50) NOT NULL
)


-- CREATE RELATIONSHIP MANAGER TABLE
CREATE TABLE RelationshipManagers(
ManagerID VARCHAR(10) PRIMARY KEY,
ManagerName VARCHAR(100) NOT NULL
)


-- CREATE BRANCH TABLE
CREATE TABLE Branches(
BranchID VARCHAR(10) PRIMARY KEY,
BranchName VARCHAR(100) NOT NULL,
City VARCHAR(50) NOT NULL,
ManagerID VARCHAR(10) NOT NULL,
CONSTRAINT FK_Branches_Managers
FOREIGN KEY (ManagerID) REFERENCES RelationshipManagers(ManagerID)
ON UPDATE CASCADE
)


-- CREATE ACCOUNT TYPES TABLE
CREATE TABLE AccountTypes(
AccountTypeID VARCHAR(10) PRIMARY KEY,
AccountType VARCHAR(30) NOT NULL UNIQUE
)


-- CREATE ACCOUNT TABLE
CREATE TABLE Accounts(
AccountID INT IDENTITY(1,1) PRIMARY KEY,
AccountNumber VARCHAR(20) NOT NULL UNIQUE,
CustomerID INT NOT NULL,
AccountTypeID VARCHAR(10) NOT NULL,
BranchID VARCHAR(10) NOT NULL,
Balance DECIMAL(15,2) NOT NULL DEFAULT 0.00,
OpeningDate DATE NOT NULL DEFAULT GETDATE(),
CONSTRAINT FK_Accounts_Customers
FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
ON DELETE CASCADE
ON UPDATE CASCADE,
CONSTRAINT FK_Accounts_AccountTypes
FOREIGN KEY (AccountTypeID) REFERENCES AccountTypes(AccountTypeID),
CONSTRAINT FK_Accounts_Branches
FOREIGN KEY (BranchID) REFERENCES Branches(BranchID),
CONSTRAINT CHK_Account_Balance CHECK (Balance >= 0)
)


-- CREATE KYC DETAILS TABLE
CREATE TABLE KYCDetails(
KYCID INT IDENTITY(1,1) PRIMARY KEY,
CustomerID INT NOT NULL UNIQUE,
KYCData NVARCHAR(MAX) NOT NULL,
CONSTRAINT FK_KYC_Customers
FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
ON DELETE CASCADE
ON UPDATE CASCADE,
CONSTRAINT CHK_KYC_JSON CHECK (ISJSON(KYCData) = 1)
)


-- INSERT INTO CUSTOMER TABLE

INSERT INTO Customers (CustomerID, CustomerName, City)
VALUES
(101, 'Arun Kumar', 'Coimbatore'),
(102, 'Priya Sharma', 'Tiruppur'),
(103, 'Karthik Raj', 'Erode'),
(104, 'Divya S', 'Coimbatore'),
(105, 'Sanjay Kumar', 'Salem'),
(106, 'Meena Devi', 'Coimbatore'),
(107, 'Vignesh R', 'Tiruppur'),
(108, 'Nithya K', 'Erode'),
(109, 'Prakash M', 'Salem'),
(110, 'Anitha R', 'Coimbatore')


-- INSERT INTO RELATIONSHIP MANAGER TABLE
INSERT INTO RelationshipManagers (ManagerID, ManagerName)
VALUES
('M01', 'Ravi'),
('M02', 'Kumar'),
('M03', 'Meena')



-- INSERT INTO BRANCH TABLE
INSERT INTO Branches (BranchID, BranchName, City, ManagerID)
VALUES
('B01', 'Gandhipuram', 'Coimbatore', 'M01'),
('B02', 'Peelamedu', 'Coimbatore', 'M02'),
('B03', 'RS Puram', 'Coimbatore', 'M03'),
('B04', 'Salem Main', 'Salem', 'M02'),
('B05', 'Erode Main', 'Erode', 'M02')


-- INSERT INTO ACCOUNT TYPES TABLE
INSERT INTO AccountTypes (AccountTypeID, AccountType)
VALUES
('AT01', 'Savings'),
('AT02', 'Current')


-- INSERT INTO ACCOUNT TABLE
INSERT INTO Accounts
(AccountNumber, CustomerID, AccountTypeID, BranchID, Balance, OpeningDate)
VALUES
('A1001', 101, 'AT01', 'B01', 25000.00, '2026-01-05'),
('A1002', 101, 'AT02', 'B01', 50000.00, '2026-01-10'),
('A1003', 102, 'AT01', 'B02', 15000.00, '2026-02-12'),
('A1004', 103, 'AT02', 'B01', 30000.00, '2026-02-15'),
('A1005', 103, 'AT01', 'B01', 20000.00, '2026-03-01'),
('A1006', 104, 'AT01', 'B03', 12000.00, '2026-03-10'),
('A1007', 105, 'AT01', 'B04', 40000.00, '2026-04-05'),
('A1008', 105, 'AT02', 'B04', 60000.00, '2026-04-15'),
('A1009', 106, 'AT02', 'B02', 35000.00, '2026-05-20'),
('A1010', 107, 'AT01', 'B01', 18000.00, '2026-06-01'),
('A1011', 108, 'AT02', 'B05', 55000.00, '2026-06-15'),
('A1012', 108, 'AT01', 'B05', 22000.00, '2026-07-05'),
('A1013', 109, 'AT01', 'B04', 28000.00, '2026-07-15'),
('A1014', 110, 'AT01', 'B03', 32000.00, '2026-08-01'),
('A1015', 110, 'AT02', 'B03', 45000.00, '2026-08-10')


-- DISPLAY THE TABLES
SELECT * FROM Customers
SELECT * FROM RelationshipManagers
SELECT * FROM Branches
SELECT * FROM AccountTypes
SELECT * FROM Accounts


-- INSERT SAMPLE DATAS IN KYC TABLE
INSERT INTO KYCDetails(CustomerID, KYCData) VALUES
(101, '{"PAN":"ABCDE1234F","Aadhaar":"XXXX-XXXX-1234"}'),
(102, '{"PAN":"FGHIJ5678K"}'),
(103, '{"Aadhaar":"XXXX-XXXX-5678","PAN":"KLMNO1234P"}')


-- QUESTION 3
-- Differentiate DROP, TRUNCATE and DELETE by Running Each on a Test Table and 
-- Recording the Effect on IDENTITY Values and Rollback

-- CREATE TEST TABLE
CREATE TABLE TestTable(
ID INT IDENTITY(1,1) PRIMARY KEY,
Name VARCHAR(50)
)


-- INSERT INTO THE TEST TABLE
INSERT INTO TestTable(Name)
VALUES
('Arun'),
('Priya'),
('Karthik')


-- DISPLAY TEST TABLE
SELECT * FROM TestTable


-- DELETE COMMAND
DELETE FROM TestTable


-- DISPLAY AFTER DELETE
SELECT * FROM TestTable


-- INSERT INTO THE TEST TABLE TO CHECK IDENITY
INSERT INTO TestTable (Name)
VALUES ('Divya')


-- DISPLAY
SELECT * FROM TestTable -- CONTINUE FROM 4


-- TRUNCATE COMMAND
TRUNCATE TABLE TestTable


-- DISPLAY AFTER TRUNCATE
SELECT * FROM TestTable


-- INSERT INTO THE TEST TABLE TO CHECK IDENITY
INSERT INTO TestTable (Name)
VALUES ('Meena')

-- DISPLAY 
SELECT * FROM TestTable -- STARTS WITH 1


-- DROP COMMAND
DROP TABLE TestTable

-- CHECK WHETHER THE TABLE EXISTS OR NOT
SELECT * FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME='TestTable'


-- ROLLBACK OPERATIONS
-- CREATE TABLE
CREATE TABLE TestTable(
ID INT IDENTITY(1,1) PRIMARY KEY,
Name VARCHAR(50)
)


-- INSERT INTO THE TEST TABLE
INSERT INTO TestTable (Name)
VALUES ('Arun'), ('Priya'), ('Karthik')


-- TEST DELETE ROLLBACK
-- START THE TRANSACTION
BEGIN TRANSACTION


-- DELETE THE TEST TABLE
DELETE FROM TestTable


-- ROLLBACK TRANSACTION
ROLLBACK TRANSACTION


-- DISPLAY
SELECT * FROM TestTable


-- TEST TRUNCATE ROLLBACK
-- START THE TRANSACTION
BEGIN TRANSACTION


-- TRUNCATE THE TEST TABLE
TRUNCATE TABLE TestTable


-- ROLLBACK TRANSACTION
ROLLBACK TRANSACTION


-- DISPLAY
SELECT * FROM TestTable


-- -- TEST DROP ROLLBACK
-- START THE TRANSACTION
BEGIN TRANSACTION


-- DROP THE TEST TABLE
DROP TABLE TestTable


-- ROLLBACK TRANSACTION
ROLLBACK TRANSACTION


-- DISPLAY
SELECT * FROM TestTable


-- QUESTION 4
-- Insert, update and delete records using the OUTPUT clause
-- to capture the deleted rows into an archive table


-- CREATE ARCHIVE TABLE
CREATE TABLE AccountArchive(
ArchiveID INT IDENTITY(1,1) PRIMARY KEY,
ActionType VARCHAR(20) NOT NULL,
AccountID INT NOT NULL,
AccountNumber VARCHAR(20) NOT NULL,
CustomerID INT NOT NULL,
AccountTypeID VARCHAR(10) NOT NULL,
BranchID VARCHAR(10) NOT NULL,
Balance DECIMAL(15,2) NOT NULL,
OpeningDate DATE NOT NULL,
ArchivedDate DATETIME DEFAULT GETDATE()
)


-- INSERT RECORD USING OUTPUT CLAUSE
-- Captures the newly inserted account details into the archive table

INSERT INTO Accounts
(AccountNumber, CustomerID, AccountTypeID, BranchID, Balance, OpeningDate)
OUTPUT
'INSERT',
INSERTED.AccountID,
INSERTED.AccountNumber,
INSERTED.CustomerID,
INSERTED.AccountTypeID,
INSERTED.BranchID,
INSERTED.Balance,
INSERTED.OpeningDate
INTO AccountArchive
(ActionType, AccountID, AccountNumber, CustomerID,
AccountTypeID, BranchID, Balance, OpeningDate)
VALUES
('A1016', 101, 'AT01', 'B01', 30000.00, '2026-09-15')


-- DISPLAY ARCHIVE TABLE
SELECT * FROM AccountArchive


-- UPDATE RECORD USING OUTPUT CLAUSE
-- Captures the old account details before updating the balance

UPDATE Accounts
SET Balance = 35000.00
OUTPUT
'UPDATE',
DELETED.AccountID,
DELETED.AccountNumber,
DELETED.CustomerID,
DELETED.AccountTypeID,
DELETED.BranchID,
DELETED.Balance,
DELETED.OpeningDate
INTO AccountArchive
(ActionType, AccountID, AccountNumber, CustomerID,
AccountTypeID, BranchID, Balance, OpeningDate)
WHERE AccountNumber = 'A1016'


-- DISPLAY UPDATED ACCOUNT DETAILS
SELECT * FROM Accounts
WHERE AccountNumber = 'A1016'


-- DISPLAY OLD RECORDS IN ARCHIVE TABLE
SELECT * FROM AccountArchive


-- DELETE RECORD USING OUTPUT CLAUSE
-- Captures the deleted account details before deletion

DELETE FROM Accounts
OUTPUT
'DELETE',
DELETED.AccountID,
DELETED.AccountNumber,
DELETED.CustomerID,
DELETED.AccountTypeID,
DELETED.BranchID,
DELETED.Balance,
DELETED.OpeningDate
INTO AccountArchive
(ActionType, AccountID, AccountNumber, CustomerID,
AccountTypeID, BranchID, Balance, OpeningDate)
WHERE AccountNumber = 'A1016'


-- DISPLAY ACCOUNTS TABLE AFTER DELETION
SELECT * FROM Accounts


-- DISPLAY ARCHIVE TABLE AFTER DELETION
SELECT * FROM AccountArchive



-- QUESTION 5
-- Use WHERE with AND, OR, IN, BETWEEN and LIKE to retrieve accounts opened in the last quarter with a balance above a threshold; 
-- use column and table aliases

-- WHERE WITH AND
-- Displays accounts that have a balance greater than ₹25,000 AND belong to the Savings account type
SELECT A.AccountNumber, C.CustomerName,A.Balance,A.OpeningDate
FROM Accounts AS A
INNER JOIN Customers AS C
ON A.CustomerID = C.CustomerID
WHERE A.Balance > 25000
AND A.AccountTypeID = 'AT01'


-- WHERE WITH OR
-- Displays accounts that belong to either Savings or Current account types
SELECT A.AccountNumber,C.CustomerName,A.Balance,A.AccountTypeID
FROM Accounts AS A
INNER JOIN Customers AS C
ON A.CustomerID = C.CustomerID
WHERE A.AccountTypeID = 'AT01'
OR A.AccountTypeID = 'AT02'


-- WHERE WITH IN
-- Displays accounts belonging to branches B01, B02 or B03
SELECT A.AccountNumber,C.CustomerName,A.Balance,B.BranchName
FROM Accounts AS A
INNER JOIN Customers AS C
ON A.CustomerID = C.CustomerID
INNER JOIN Branches AS B
ON A.BranchID = B.BranchID
WHERE A.BranchID IN ('B01', 'B02', 'B03')


-- WHERE WITH BETWEEN
-- Displays accounts whose balance is between ₹20,000 and ₹50,000, including both values
SELECT A.AccountNumber,C.CustomerName,A.Balance,A.OpeningDate
FROM Accounts AS A
INNER JOIN Customers AS C
ON A.CustomerID = C.CustomerID
WHERE A.Balance BETWEEN 20000 AND 50000


-- WHERE WITH LIKE
-- Displays customers whose names start with the letter 'A'
SELECT A.AccountNumber,C.CustomerName,A.Balance
FROM Accounts AS A
INNER JOIN Customers AS C
ON A.CustomerID = C.CustomerID
WHERE C.CustomerName LIKE 'A%'


-- WHERE WITH COLUMN ALIAS AND TABLE ALIAS
-- Displays account number, customer name, account balance and branch name for accounts having a balance greater than ₹20,000
SELECT A.AccountNumber AS Acc_No,C.CustomerName AS Customer,A.Balance AS Account_Balance,B.BranchName AS Branch
FROM Accounts AS A
INNER JOIN Customers AS C
ON A.CustomerID = C.CustomerID
INNER JOIN Branches AS B
ON A.BranchID = B.BranchID
WHERE A.Balance > 20000


-- Retrieve Accounts Opened in the Last Quarter with Balance Above a Threshold
SELECT A.AccountNumber AS Acc_No,C.CustomerName AS Customer,A.Balance AS Account_Balance,
A.OpeningDate AS Date_Opened,B.BranchName AS Branch
FROM Accounts AS A
INNER JOIN Customers AS C
ON A.CustomerID = C.CustomerID
INNER JOIN Branches AS B
ON A.BranchID = B.BranchID
WHERE A.OpeningDate BETWEEN '2026-07-01' AND '2026-09-30'
AND A.Balance > 25000