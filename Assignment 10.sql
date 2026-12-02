CREATE DATABASE PriceManagementDB;
GO

USE PriceManagementDB;
GO

CREATE TABLE ProductPrice
(
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(50),
    CostPrice DECIMAL(10,2),
    Price DECIMAL(10,2)
);

-- Stores successful price changes
CREATE TABLE PriceAudit
(
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT,
    OldPrice DECIMAL(10,2),
    NewPrice DECIMAL(10,2),
    ChangedBy VARCHAR(100),
    ChangedAt DATETIME2
);

-- Stores rejected price changes
CREATE TABLE RejectedPriceAttempts
(
    AttemptID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT,
    AttemptedPrice DECIMAL(10,2),
    CostPrice DECIMAL(10,2),
    AttemptedBy VARCHAR(100),
    AttemptedAt DATETIME2
);
GO


INSERT INTO ProductPrice
VALUES
(1, 'Laptop', 30000, 40000),
(2, 'Mouse', 300, 500),
(3, 'Keyboard', 600, 900),
(4, 'Monitor', 7000, 10000);
GO


--  QUESTION 1
--Create an AFTER UPDATE trigger on ProductPrice that writes old price, new price, user and time into PriceAudit .


CREATE TRIGGER trg_PriceAudit
ON ProductPrice
AFTER UPDATE
AS
BEGIN

    INSERT INTO PriceAudit
        (ProductID, OldPrice, NewPrice, ChangedBy, ChangedAt)
    SELECT
        i.ProductID,
        d.Price,
        i.Price,
        SUSER_SNAME(),
        SYSDATETIME()
    FROM inserted i
    INNER JOIN deleted d
        ON i.ProductID = d.ProductID
    WHERE i.Price <> d.Price;
END;
GO


--QUESTION 2 
--Create an INSTEAD OF UPDATE trigger that rejects any price below cost and logs the rejected attempt.

CREATE TRIGGER trg_CheckPrice
ON ProductPrice
INSTEAD OF UPDATE
AS
BEGIN

    IF EXISTS
    (
        SELECT 1
        FROM inserted
        WHERE Price < CostPrice
    )
    BEGIN
        -- Record rejected rows
        INSERT INTO RejectedPriceAttempts
            (ProductID, AttemptedPrice, CostPrice,
             AttemptedBy, AttemptedAt)
        SELECT
            ProductID,
            Price,
            CostPrice,
            SUSER_SNAME(),
            SYSDATETIME()
        FROM inserted
        WHERE Price < CostPrice;

        PRINT 'Update rejected: Price cannot be below cost.';

        -- Reject the entire UPDATE statement
        RETURN;
    END;

    -- If all prices are valid, perform the update
    UPDATE p
    SET
        p.ProductName = i.ProductName,
        p.CostPrice = i.CostPrice,
        p.Price = i.Price
    FROM ProductPrice p
    INNER JOIN inserted i
        ON p.ProductID = i.ProductID;
END;
GO





























--  QUESTION 3 - Test with single-row and multi-row updates and submit the evidence.

-- Valid update
UPDATE ProductPrice
SET Price = 45000
WHERE ProductID = 1;

-- Check updated product
SELECT * FROM ProductPrice;

-- Check audit history
SELECT * FROM PriceAudit;
GO


--  TEST MULTI-ROW UPDATE


-- Update two products together
UPDATE ProductPrice
SET Price = Price + 100
WHERE ProductID IN (2, 3);

-- Both changes should be recorded
SELECT * FROM ProductPrice;

SELECT * FROM PriceAudit;
GO

/*========================================================
  TEST REJECTED SINGLE-ROW UPDATE
========================================================*/

-- Laptop cost is 30000.
-- Attempting to set price to 20000 must be rejected.

UPDATE ProductPrice
SET Price = 20000
WHERE ProductID = 1;

-- Price should remain unchanged
SELECT * FROM ProductPrice;

-- Rejected attempt should be recorded
SELECT * FROM RejectedPriceAttempts;
GO

/*========================================================
  TEST REJECTED MULTI-ROW UPDATE
========================================================*/

-- Both attempted prices are below their cost.
-- Entire UPDATE statement must be rejected.

UPDATE ProductPrice
SET Price = 250
WHERE ProductID IN (2, 3);

-- Original prices should remain unchanged
SELECT * FROM ProductPrice;

-- Rejected attempts should be recorded
SELECT * FROM RejectedPriceAttempts;
GO

/*========================================================
  QUESTION 5
  DYNAMIC SQL REPORT PROCEDURE
========================================================*/

CREATE PROCEDURE usp_ProductPriceReport
    @SortColumn SYSNAME,
    @SortDirection VARCHAR(4),
    @MinPrice DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;

    -- Allow only valid column names
    IF @SortColumn NOT IN
       ('ProductID', 'ProductName', 'CostPrice', 'Price')
    BEGIN
        THROW 50001, 'Invalid sort column.', 1;
    END;

    -- Allow only ASC or DESC
    SET @SortDirection = UPPER(@SortDirection);

    IF @SortDirection NOT IN ('ASC', 'DESC')
    BEGIN
        THROW 50002, 'Invalid sort direction.', 1;
    END;

    DECLARE @SQL NVARCHAR(MAX);

    SET @SQL =
        N'SELECT ProductID, ProductName, CostPrice, Price
          FROM dbo.ProductPrice
          WHERE Price >= @MinimumPrice
          ORDER BY ' + QUOTENAME(@SortColumn)
          + N' ' + @SortDirection;

    -- Execute parameterized dynamic SQL
    EXEC sp_executesql
        @SQL,
        N'@MinimumPrice DECIMAL(10,2)',
        @MinimumPrice = @MinPrice;
END;
GO

/*========================================================
  TEST REPORT PROCEDURE
========================================================*/

-- Sort by price in ascending order
EXEC usp_ProductPriceReport
    @SortColumn = 'Price',
    @SortDirection = 'ASC',
    @MinPrice = 0;

-- Sort by product name in descending order
EXEC usp_ProductPriceReport
    @SortColumn = 'ProductName',
    @SortDirection = 'DESC',
    @MinPrice = 500;
GO

/*========================================================
  TEST SQL INJECTION ATTEMPT
========================================================*/

BEGIN TRY

    EXEC usp_ProductPriceReport
        @SortColumn = 'Price; DROP TABLE ProductPrice;--',
        @SortDirection = 'ASC',
        @MinPrice = 0;

END TRY
BEGIN CATCH

    PRINT 'SQL injection attempt rejected.';
    PRINT ERROR_MESSAGE();

END CATCH;
GO

/*========================================================
  FINAL RESULT
========================================================*/

SELECT * FROM ProductPrice;

SELECT * FROM PriceAudit;

SELECT * FROM RejectedPriceAttempts;
GO
