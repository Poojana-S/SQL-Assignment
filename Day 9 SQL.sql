-- CREATE DB
CREATE DATABASE InsDB

-- USE DB
USE InsDB

-- CREATE TABLES
CREATE TABLE Policy(
PolicyID INT PRIMARY KEY,
CustomerName VARCHAR(100),
AgentID INT,
PolicyType VARCHAR(50),
Premium DECIMAL(10,2),
PolicyStatus VARCHAR(20),
StartDate DATE,
RenewalDate DATE
)

CREATE TABLE Claim(
ClaimID INT PRIMARY KEY,
PolicyID INT,
ClaimStatus VARCHAR(20),
ClaimAmount DECIMAL(10,2),
FOREIGN KEY (PolicyID) REFERENCES Policy(PolicyID)
)

CREATE TABLE PolicyAudit(
AuditID INT IDENTITY(1,1) PRIMARY KEY,
PolicyID INT,
OldPremium DECIMAL(10,2),
NewPremium DECIMAL(10,2),
AuditDate DATETIME DEFAULT GETDATE(),
Action VARCHAR(50)
)

-- INSERT INTO THE TABLE
INSERT INTO Policy VALUES
(101, 'Arun', 501, 'Life', 10000, 'Active','2025-12-01', DATEADD(DAY,30,CAST(GETDATE() AS DATE))),
(102, 'Bala', 502, 'Health', 15000, 'Active','2025-11-15', DATEADD(DAY,30,CAST(GETDATE() AS DATE))),
(103, 'Charan', 501, 'Vehicle', 8000, 'Inactive','2025-10-01', DATEADD(DAY,60,CAST(GETDATE() AS DATE))),
(104, 'Divya', 503, 'Life', 12000, 'Active','2025-12-10', DATEADD(DAY,30,CAST(GETDATE() AS DATE)))

INSERT INTO Claim VALUES
(1, 101, 'Closed', 5000),
(2, 102, 'Pending', 3000),
(3, 103, 'Closed', 2000),
(4, 104, 'Closed', 1000)



-- QUERY 1
-- Create vw_PolicyDue that lists policies due in 30 days without sensitive columns
CREATE VIEW vw_PolicyDue
AS
SELECT PolicyID,CustomerName,AgentID,PolicyType,Premium,RenewalDate,PolicyStatus
FROM Policy
WHERE RenewalDate >= CAST(GETDATE() AS DATE)
AND RenewalDate < DATEADD(DAY,31,CAST(GETDATE() AS DATE))
AND PolicyStatus = 'Active'

-- Execute the view
SELECT * FROM vw_PolicyDue

-- QUERY 2
-- Write usp_RenewPolicy with validation (active policy, no pending claim), premium recalculation and an audit row in one transaction
CREATE PROCEDURE usp_RenewPolicy
    @PolicyID INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @OldPremium DECIMAL(10,2);
    DECLARE @NewPremium DECIMAL(10,2);
    DECLARE @PolicyStatus VARCHAR(20);
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Get policy details and lock the policy row
        SELECT
            @OldPremium = Premium,
            @PolicyStatus = PolicyStatus
        FROM Policy WITH (UPDLOCK)
        WHERE PolicyID = @PolicyID;

        -- Validate policy existence
        IF @OldPremium IS NULL
        BEGIN
            THROW 50001, 'Policy does not exist.', 1;
        END

        -- Validate active policy
        IF @PolicyStatus <> 'Active'
        BEGIN
            THROW 50002, 'Policy is not active.', 1;
        END

        -- Check pending claims
        IF EXISTS
        (
            SELECT 1
            FROM Claim
            WHERE PolicyID = @PolicyID
              AND ClaimStatus = 'Pending'
        )
        BEGIN
            THROW 50003, 'Policy has pending claims.', 1;
        END

        -- Calculate renewal premium
        SET @NewPremium =
            dbo.fn_PremiumWithNoClaimDiscount(@PolicyID, @OldPremium);

        -- Update premium and renewal date
        UPDATE Policy
        SET Premium = @NewPremium,
            RenewalDate = DATEADD(YEAR, 1, RenewalDate)
        WHERE PolicyID = @PolicyID;

        -- Insert audit record
        INSERT INTO PolicyAudit
        (PolicyID, OldPremium, NewPremium, Action)
        VALUES
        (@PolicyID, @OldPremium, @NewPremium, 'Policy Renewed');

        COMMIT TRANSACTION;
    END TRY

    BEGIN CATCH
        IF @@TRANSCOUNT > 0
            ROLLBACK TRANSACTION;
        
    END CATCH;
END;


-- EXECUTE PROCEDURE
EXEC usp_RenewPolicy @PolicyID = 101;

-- CHECK UPDATED POLICY
SELECT * FROM Policy;

-- CHECK AUDIT RECORD
SELECT * FROM PolicyAudit;

-- QUERY 3
-- Create a scalar function that calculates premium after applying a no-claim discount
-- 10% discount
-- SCALAR
CREATE FUNCTION fn_PremiumWithNoClaimDiscount
(
    @PolicyID INT,
    @Premium DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @NewPremium DECIMAL(10,2);
    IF NOT EXISTS
    (
        SELECT 1
        FROM Claim
        WHERE PolicyID = @PolicyID
    )
    BEGIN
        SET @NewPremium = @Premium * 0.90;
    END
    ELSE
    BEGIN
        SET @NewPremium = @Premium;
    END
    RETURN @NewPremium;
END;


-- EXECUTE THE SCALAR FUNCTION
SELECT
    PolicyID,
    CustomerName,
    Premium,
    dbo.fn_PremiumWithNoClaimDiscount(PolicyID, Premium)
        AS DiscountedPremium
FROM Policy;


-- INLINE TABLE-VALUED FUNCTION
CREATE FUNCTION fn_AgentRenewalQuotes
(
    @AgentID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        PolicyID,
        CustomerName,
        AgentID,
        PolicyType,
        Premium AS CurrentPremium,
        Premium * 1.10 AS RenewalQuote,
        RenewalDate
    FROM Policy
    WHERE AgentID = @AgentID
      AND PolicyStatus = 'Active'
);


-- EXECUTE THE INLINE FUNCTION
SELECT *
FROM dbo.fn_AgentRenewalQuotes(501);


-- QUERY 4
-- Write a cursor over policies with a lapsed premium, update the status and log each change. Then rewrite it as a set-based UPDATE
-- CREATE CUSROR
DECLARE PolicyCursor CURSOR 
FOR
SELECT PolicyID, PolicyStatus
FROM Policy
WHERE RenewalDate < CAST(GETDATE() AS DATE)
AND PolicyStatus = 'Active';

-- OPEN POLICY
OPEN PolicyCursor;

-- DECLARE VARIABLE TO HOLD CURRENT ROW
DECLARE @PolicyID INT
DECLARE @OldStatus VARCHAR(20)

-- FETCH THE FIRST ROW
FETCH NEXT FROM PolicyCursor
INTO @PolicyID, @OldStatus;

WHILE @@FETCH_STATUS=0
BEGIN
    -- Update policy status
    UPDATE Policy
    SET PolicyStatus = 'Lapsed'
    WHERE PolicyID = @PolicyID;

    -- Log the status change
    INSERT INTO PolicyAudit(PolicyID, OldPremium, NewPremium, Action)
    SELECT PolicyID,Premium,Premium,
        'Policy Status Changed: Active to Lapsed'
    FROM Policy
    WHERE PolicyID=@PolicyID

    FETCH NEXT FROM PolicyCursor
    INTO @PolicyID,@OldStatus
END
CLOSE PolicyCursor
DEALLOCATE PolicyCursor

-- CHECK
SELECT * FROM Policy
SELECT * FROM PolicyAudit

-- WITHOUT CURSOR (USING UPDATE)
UPDATE Policy
SET PolicyStatus='Lapsed'
OUTPUT
    deleted.PolicyID,
    deleted.Premium,
    inserted.Premium,
    'Policy Status Changed: Active to Lapsed'
INTO PolicyAudit(PolicyID,OldPremium,NewPremium,Action)
WHERE RenewalDate<CAST(GETDATE() AS DATE)
AND PolicyStatus = 'Active'


-- QUERY 5
-- Create a dynamic SQL search procedure that is safe from SQL injection using sp_executesql with parameters

CREATE PROCEDURE spSearchPolicy
    @CustomerName VARCHAR(100) = NULL,
    @PolicyType VARCHAR(50) = NULL,
    @AgentID INT = NULL
AS
BEGIN
    SET NOCOUNT ON
    DECLARE @SQL NVARCHAR(MAX)
    SET @SQL = 'SELECT PolicyID,CustomerName,AgentID,PolicyType,Premium,PolicyStatus,RenewalDate FROM Policy WHERE 1 = 1'
    IF @CustomerName IS NOT NULL
        SET @SQL = @SQL +
        ' AND CustomerName LIKE ''%'' + @CustomerName + ''%'''

    IF @PolicyType IS NOT NULL
        SET @SQL = @SQL +
        ' AND PolicyType = @PolicyType'

    IF @AgentID IS NOT NULL
        SET @SQL = @SQL +
        ' AND AgentID = @AgentID'

    EXEC sp_executesql
        @SQL,
        N'@CustomerName VARCHAR(100),
          @PolicyType VARCHAR(50),
          @AgentID INT',
        @CustomerName = @CustomerName,
        @PolicyType = @PolicyType,
        @AgentID = @AgentID
END

-- EXECUTE
-- Search by customer name
EXEC spSearchPolicy @CustomerName = 'Arun'

-- Search by policy type
EXEC spSearchPolicy @PolicyType = 'Life'

-- Search by agent ID
EXEC spSearchPolicy @AgentID = 501

-- Search using multiple conditions
EXEC spSearchPolicy @CustomerName = 'Arun', @PolicyType = 'Life', @AgentID = 501

-- Display all policies
EXEC spSearchPolicy