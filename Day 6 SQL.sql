-- CREATE DB
CREATE DATABASE InsuranceDB


-- USE DB
USE InsuranceDB


-- CREATE CUSTOMER TABLE
CREATE TABLE Customers(
CustomerID INT PRIMARY KEY,
CustomerName VARCHAR(100),
DateOfBirth DATE
)


-- CREATE PRODUCT TABLE
CREATE TABLE Products(
ProductID INT PRIMARY KEY,
ProductName VARCHAR(100)
)


-- CREATE AGENTS TABLE
CREATE TABLE Agents(
AgentID INT PRIMARY KEY,
AgentName VARCHAR(100)
)


-- CREATE POLICIES TABLE
CREATE TABLE Policies(
PolicyID INT PRIMARY KEY,
PolicyNumber VARCHAR(20) UNIQUE,
CustomerID INT,
ProductID INT,
AgentID INT,
PremiumAmount DECIMAL(12,2),
StartDate DATE,
ExpiryDate DATE,
PolicyStatus VARCHAR(20),
Riders NVARCHAR(MAX),
FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
FOREIGN KEY (AgentID) REFERENCES Agents(AgentID),
CHECK (PremiumAmount > 0),
CHECK (ISJSON(Riders) = 1)
)


-- CREATE CLAIMS TABLE
CREATE TABLE Claims(
ClaimID INT PRIMARY KEY,
PolicyID INT,
ClaimAmount DECIMAL(12,2),
FOREIGN KEY (PolicyID) REFERENCES Policies(PolicyID),
CHECK (ClaimAmount >= 0)
)


-- INSERT INTO CUSTOMERS TABLE
INSERT INTO Customers(CustomerID,CustomerName,DateOfBirth)
VALUES
(101, 'Arun', '1998-05-12'),
(102, 'Priya', '1985-08-20'),
(103, 'Karthik', '2002-01-15'),
(104, 'Divya', '1975-11-10'),
(105, 'Sanjay', '1990-03-25'),
(106, 'Meena', '1965-07-18')


-- INSERT INTO PRODUCTS TABLE
INSERT INTO Products(ProductID, ProductName)
VALUES
(1, 'Life Insurance'),
(2, 'Health Insurance'),
(3, 'Vehicle Insurance')


-- INSERT INTO AGENTS TABLE
INSERT INTO Agents(AgentID, AgentName)
VALUES
(1, 'Ravi'),
(2, 'Kumar'),
(3, 'Meena'),
(4, 'Priya'),
(5, 'Arun'),
(6, 'Divya')


-- INSERT INTO POLICIES TABLE
INSERT INTO Policies(PolicyID, PolicyNumber, CustomerID, ProductID, AgentID,
 PremiumAmount, StartDate, ExpiryDate, PolicyStatus, Riders)
VALUES
(1, 'POL1001', 101, 1, 1, 12000, '2025-12-01', '2026-12-01', 'Active', '{}'),
(2, 'POL1002', 101, 2, 2, 15000, '2026-03-01', '2026-12-10', 'Active', '{}'),
(3, 'POL1003', 102, 1, 1, 18000, '2026-01-15', '2026-11-25', 'Active', '{}'),
(4, 'POL1004', 103, 2, 3, 10000, '2026-05-10', '2027-05-10', 'Active', '{}'),
(5, 'POL1005', 104, 3, 4, 9000, '2026-06-01', '2026-11-30', 'Active', '{}'),
(6, 'POL1006', 105, 1, 5, 20000, '2026-07-15', '2027-07-15', 'Active', '{}'),
(7, 'POL1007', 105, 2, 5, 14000, '2026-08-01', '2027-08-01', 'Active', '{}'),
(8, 'POL1008', 106, 3, 6, 11000, '2026-09-01', '2026-12-15', 'Active', '{}'),
(9, 'POL1009', 102, 2, 2, 16000, '2026-10-05', '2027-10-05', 'Active', '{}'),
(10, 'POL1010', 103, 1, 3, 13000, '2026-10-15', '2027-10-15', 'Active', '{}')


-- INSERT INTO CLAIMS TABLE
INSERT INTO Claims(ClaimID, PolicyID, ClaimAmount)
VALUES
(1, 1, 5000),
(2, 3, 8000),
(3, 4, 3000),
(4, 6, 10000),
(5, 8, 2500)


--QUESTION 1
-- Query 1: Policies Expiring in the Next 30 Days
SELECT * FROM Policies
WHERE ExpiryDate BETWEEN GETDATE()
AND DATEADD(DAY, 30, GETDATE())


-- Query 2: Premium Per Product
SELECT P.ProductName, SUM(PL.PremiumAmount) AS TotalPremium
FROM Policies PL
INNER JOIN Products P
ON PL.ProductID = P.ProductID
GROUP BY P.ProductName


-- Query 3: Customers With More Than One Active Policy
SELECT C.CustomerID, C.CustomerName,
COUNT(P.PolicyID) ActivePolicyCount
FROM Customers C
INNER JOIN Policies P
ON C.CustomerID = P.CustomerID
WHERE P.PolicyStatus = 'Active'
GROUP BY C.CustomerID, C.CustomerName
HAVING COUNT(P.PolicyID) > 1;


-- Query 4: Claim Ratio Per Product
SELECT P.ProductName,
SUM(C.ClaimAmount) AS TotalClaims,
SUM(PL.PremiumAmount) AS TotalPremium,
CAST(
    SUM(C.ClaimAmount) * 100.0 /
    NULLIF(SUM(PL.PremiumAmount), 0)
    AS DECIMAL(10,2)
) AS ClaimRatio
FROM Products P
INNER JOIN Policies PL
ON P.ProductID = PL.ProductID
LEFT JOIN Claims C
ON PL.PolicyID = C.PolicyID
GROUP BY P.ProductName


-- Query 5: Policies Without Claims
SELECT P.PolicyID,P.PolicyNumber,P.PremiumAmount
FROM Policies P
LEFT JOIN Claims C
ON P.PolicyID = C.PolicyID
WHERE C.PolicyID IS NULL


-- Query 6: Average Premium By Age Band
SELECT
CASE
    WHEN DATEDIFF(YEAR, C.DateOfBirth, GETDATE()) < 25
        THEN 'Below 25'
    WHEN DATEDIFF(YEAR, C.DateOfBirth, GETDATE()) BETWEEN 25 AND 40
        THEN '25-40'
    WHEN DATEDIFF(YEAR, C.DateOfBirth, GETDATE()) BETWEEN 41 AND 60
        THEN '41-60'
    ELSE 'Above 60'
END AS AgeBand,
AVG(P.PremiumAmount) AS AveragePremium
FROM Customers C
INNER JOIN Policies P
ON C.CustomerID = P.CustomerID
GROUP BY
CASE
    WHEN DATEDIFF(YEAR, C.DateOfBirth, GETDATE()) < 25
        THEN 'Below 25'
    WHEN DATEDIFF(YEAR, C.DateOfBirth, GETDATE()) BETWEEN 25 AND 40
        THEN '25-40'
    WHEN DATEDIFF(YEAR, C.DateOfBirth, GETDATE()) BETWEEN 41 AND 60
        THEN '41-60'
    ELSE 'Above 60'
END

-- Query 7: Monthly New Policies
SELECT YEAR(StartDate) AS PolicyYear,MONTH(StartDate) AS PolicyMonth,COUNT(PolicyID) AS TotalNewPolicies
FROM Policies
GROUP BY YEAR(StartDate),MONTH(StartDate)
ORDER BY PolicyYear,PolicyMonth


-- Query 8: Top 5 Agents By Premium
SELECT TOP 5 A.AgentID,A.AgentName,SUM(P.PremiumAmount) AS TotalPremium
FROM Agents A
INNER JOIN Policies P
ON A.AgentID = P.AgentID
GROUP BY A.AgentID,A.AgentName
ORDER BY TotalPremium DESC


-- QUESTION 2
-- Query 1: Calculate Customer Age and Age Band
SELECT
CustomerID,
CustomerName,
DateOfBirth,
DATEDIFF(YEAR, DateOfBirth, GETDATE()) AS CustomerAge,
CASE
    WHEN DATEDIFF(YEAR, DateOfBirth, GETDATE()) < 25
        THEN 'Below 25'
    WHEN DATEDIFF(YEAR, DateOfBirth, GETDATE()) BETWEEN 25 AND 40
        THEN '25-40'
    WHEN DATEDIFF(YEAR, DateOfBirth, GETDATE()) BETWEEN 41 AND 60
        THEN '41-60'
    ELSE 'Above 60'
END AS AgeBand
FROM Customers


-- Query 2: Mask Policy Numbers
SELECT PolicyID,PolicyNumber,
CONCAT('XXXX', RIGHT(PolicyNumber, 4)) AS MaskedPolicyNumber
FROM Policies


-- Query 3: Calculate Renewal Date
SELECT PolicyID,PolicyNumber,ExpiryDate,
DATEADD(DAY, 30, ExpiryDate) AS RenewalReminderDate
FROM Policies


-- QUESTION 3
-- Query 1: Insert JSON Policy Rider Data
UPDATE Policies
SET Riders = '{"riders":["Critical Illness","Accidental Death"]}'
WHERE PolicyID = 1

UPDATE Policies
SET Riders = '{"riders":["Critical Illness"]}'
WHERE PolicyID = 3

UPDATE Policies
SET Riders = '{"riders":["Hospital Cash"]}'
WHERE PolicyID = 4


-- Query 2: Retrieve JSON Rider Information
SELECT PolicyID, PolicyNumber,JSON_VALUE(Riders, '$.riders[0]') AS FirstRider
FROM Policies


-- Query 3: Policies with Critical Illness Rider
SELECT P.PolicyID,
P.PolicyNumber,
J.RiderName
FROM Policies P
CROSS APPLY OPENJSON(P.Riders, '$.riders')
WITH (
    RiderName VARCHAR(100) '$'
) AS J
WHERE J.RiderName = 'Critical Illness'


-- QUESTION 4
-- Query 1: GROUP BY with HAVING
SELECT P.ProductName,SUM(PL.PremiumAmount) AS TotalPremium
FROM Products P
INNER JOIN Policies PL ON P.ProductID = PL.ProductID
GROUP BY P.ProductName
HAVING SUM(PL.PremiumAmount) > 25000


-- Query 2: Difference Between WHERE and HAVING
SELECT P.ProductName,SUM(PL.PremiumAmount) AS TotalPremium
FROM Products P
INNER JOIN Policies PL
ON P.ProductID = PL.ProductID
WHERE PL.PolicyStatus = 'Active'
GROUP BY P.ProductName
HAVING SUM(PL.PremiumAmount) > 25000


-- QUESTION 5
-- INNER JOIN
SELECT C.CustomerID,C.CustomerName,P.PolicyNumber
FROM Customers C
INNER JOIN Policies P
ON C.CustomerID = P.CustomerID


-- LEFT JOIN
SELECT P.PolicyNumber,P.PremiumAmount,C.ClaimID,C.ClaimAmount
FROM Policies P
LEFT JOIN Claims C
ON P.PolicyID = C.PolicyID


-- RIGHT JOIN
SELECT C.CustomerID,C.CustomerName,P.PolicyNumber
FROM Policies P
RIGHT JOIN Customers C
ON P.CustomerID = C.CustomerID


-- CROSS JOIN
SELECT P.ProductName,A.AgentName
FROM Products P
CROSS JOIN Agents A

-- FULL JOIN
SELECT C.CustomerID,
C.CustomerName,
P.PolicyNumber,
P.PremiumAmount
FROM Customers C
FULL OUTER JOIN Policies P
ON C.CustomerID = P.CustomerID
