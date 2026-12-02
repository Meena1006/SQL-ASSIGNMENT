
CREATE DATABASE Assignment9Db;
GO

USE Assignment9Db;
GO



CREATE TABLE Products
(
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(50),
    StockQuantity INT,
    CostPrice DECIMAL(10,2),
    SupplierName VARCHAR(50),
    SellingPrice DECIMAL(10,2)
);

CREATE TABLE Orders
(
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT,
    OrderDate DATE,
    OrderStatus VARCHAR(20)
);

CREATE TABLE OrderLines
(
    OrderLineID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT FOREIGN KEY REFERENCES Orders(OrderID),
    ProductID INT FOREIGN KEY REFERENCES Products(ProductID),
    Quantity INT,
    UnitPrice DECIMAL(10,2)
);

CREATE TABLE FollowUps
(
    FollowUpID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT,
    FollowUpNote VARCHAR(100)
);
GO


INSERT INTO Products
VALUES
(1, 'Laptop', 20, 30000, 'ABC Suppliers', 40000),
(2, 'Mouse', 5, 300, 'XYZ Suppliers', 500),
(3, 'Keyboard', 15, 600, 'ABC Suppliers', 900),
(4, 'Monitor', 3, 7000, 'PQR Suppliers', 10000);

INSERT INTO Orders (CustomerID, OrderDate, OrderStatus)
VALUES
(101, DATEADD(DAY, -5, CAST(GETDATE() AS DATE)), 'Pending'),
(102, DATEADD(DAY, -4, CAST(GETDATE() AS DATE)), 'Pending'),
(103, DATEADD(DAY, -2, CAST(GETDATE() AS DATE)), 'Shipped'),
(101, CAST(GETDATE() AS DATE), 'Pending');

INSERT INTO OrderLines (OrderID, ProductID, Quantity, UnitPrice)
VALUES
(1, 1, 1, 40000),
(1, 2, 2, 500),
(2, 3, 2, 900),
(3, 4, 1, 10000),
(4, 2, 1, 500);
GO

-- 1.	Create vw_OrderSummary (hiding cost price and supplier columns) and vw_LowStock; 
--demonstrate an updatable view with WITH CHECK OPTION.



CREATE VIEW dbo.vw_OrderSummary
AS
SELECT
    o.OrderID,
    o.CustomerID,
    o.OrderDate,
    o.OrderStatus,
    p.ProductName,
    ol.Quantity,
    ol.UnitPrice,
    ol.Quantity * ol.UnitPrice AS LineTotal
FROM Orders o
INNER JOIN OrderLines ol
    ON o.OrderID = ol.OrderID
INNER JOIN Products p
    ON ol.ProductID = p.ProductID;
GO

-- View 2: Products having low stock

CREATE VIEW dbo.vw_LowStock
AS
SELECT
    ProductID,
    ProductName,
    StockQuantity
FROM Products
WHERE StockQuantity < 10;
GO

-- View 3: Updatable view with CHECK OPTION

CREATE VIEW dbo.vw_PendingOrders
AS
SELECT
    OrderID,
    CustomerID,
    OrderDate,
    OrderStatus
FROM Orders
WHERE OrderStatus = 'Pending'
WITH CHECK OPTION;
GO


-- Demonstrate an update through the view
-- This update is allowed because the order remains Pending.

UPDATE dbo.vw_PendingOrders
SET OrderDate = CAST(GETDATE() AS DATE)
WHERE OrderID = 1;
GO

/*
2.	Create an indexed view for daily sales totals using SCHEMABINDING and note the restrictions you hit.
*/


CREATE VIEW dbo.vw_DailySales
WITH SCHEMABINDING
AS
SELECT
    o.OrderDate,
    COUNT_BIG(*) AS TotalOrderLines,
    SUM(ol.Quantity * ol.UnitPrice) AS DailySales
FROM dbo.Orders o
INNER JOIN dbo.OrderLines ol
    ON o.OrderID = ol.OrderID
GROUP BY o.OrderDate;
GO

-- First index must be a unique clustered index.
-- OrderDate is the grouping column and the key.

CREATE UNIQUE CLUSTERED INDEX IX_DailySales_Date
ON dbo.vw_DailySales(OrderDate);
GO


/*3.	Write usp_PlaceOrder with input parameters and an OUTPUT parameter returning the order number; 
validate stock, insert the order and lines and update stock in one transaction with TRY...CATCH.*/

CREATE PROCEDURE dbo.usp_PlaceOrder
    @CustomerID INT,
    @ProductID INT,
    @Quantity INT,
    @OrderNumber INT OUTPUT
AS
BEGIN

    DECLARE @Stock INT;
    DECLARE @Price DECIMAL(10,2);

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Validate quantity
        IF @Quantity <= 0
            THROW 50001, 'Quantity must be greater than zero.', 1;

        -- Get product stock and selling price
        SELECT
            @Stock = StockQuantity,
            @Price = SellingPrice
        FROM Products
        WHERE ProductID = @ProductID;

        -- Validate product
        IF @Stock IS NULL
            THROW 50002, 'Product does not exist.', 1;

        -- Validate stock
        IF @Stock < @Quantity
            THROW 50003, 'Insufficient stock.', 1;

        -- Create order
        INSERT INTO Orders
            (CustomerID, OrderDate, OrderStatus)
        VALUES
            (@CustomerID, CAST(GETDATE() AS DATE), 'Pending');

        -- Return generated order number
        SET @OrderNumber = SCOPE_IDENTITY();

        -- Insert order details
        INSERT INTO OrderLines
            (OrderID, ProductID, Quantity, UnitPrice)
        VALUES
            (@OrderNumber, @ProductID, @Quantity, @Price);

        -- Reduce product stock
        UPDATE Products
        SET StockQuantity = StockQuantity - @Quantity
        WHERE ProductID = @ProductID;

        COMMIT TRANSACTION;

        PRINT 'Order placed successfully.';
    END TRY

    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        SET @OrderNumber = NULL;

        PRINT 'Order failed.';
        THROW;
    END CATCH
END;
GO

-- Execute stored procedure

DECLARE @NewOrderNumber INT;

EXEC dbo.usp_PlaceOrder
    @CustomerID = 105,
    @ProductID = 1,
    @Quantity = 2,
    @OrderNumber = @NewOrderNumber OUTPUT;

SELECT @NewOrderNumber AS GeneratedOrderNumber;
GO

/*4.	Create a scalar function fn_OrderTotalWithTax and an inline table-valued function for a customer's orders; .*/

CREATE FUNCTION dbo.fn_OrderTotalWithTax
(
    @OrderID INT
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @Total DECIMAL(12,2);

    SELECT @Total = SUM(Quantity * UnitPrice)
    FROM OrderLines
    WHERE OrderID = @OrderID;

    RETURN ISNULL(@Total, 0) * 1.10;
END;
GO

-- Execute scalar function

SELECT
    OrderID,
    dbo.fn_OrderTotalWithTax(OrderID) AS TotalWithTax
FROM Orders;
GO


CREATE FUNCTION dbo.fn_CustomerOrders
(
    @CustomerID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        o.OrderID,
        o.OrderDate,
        o.OrderStatus,
        SUM(ol.Quantity * ol.UnitPrice) AS OrderTotal
    FROM Orders o
    INNER JOIN OrderLines ol
        ON o.OrderID = ol.OrderID
    WHERE o.CustomerID = @CustomerID
    GROUP BY
        o.OrderID,
        o.OrderDate,
        o.OrderStatus
);
GO

-- execute inline table-valued function

SELECT *
FROM dbo.fn_CustomerOrders(101);
GO



/*5.	Write a cursor (FAST_FORWARD) that creates follow-up rows for orders pending for more than three days,
then rewrite it as a set-based statement and compare.*/


DECLARE @OrderID INT;

DECLARE OrderCursor CURSOR FAST_FORWARD
FOR
    SELECT OrderID
    FROM Orders
    WHERE OrderStatus = 'Pending'
      AND OrderDate < DATEADD(DAY, -3, GETDATE());

OPEN OrderCursor;

FETCH NEXT FROM OrderCursor INTO @OrderID;

WHILE @@FETCH_STATUS = 0
BEGIN
    INSERT INTO FollowUps
        (OrderID, FollowUpNote)
    VALUES
        (@OrderID, 'Contact customer about pending order');

    FETCH NEXT FROM OrderCursor INTO @OrderID;
END;

CLOSE OrderCursor;
DEALLOCATE OrderCursor;

SELECT * FROM FollowUps;
GO

/*
  SET-BASED APPROACH
*/


INSERT INTO FollowUps
    (OrderID, FollowUpNote)
SELECT
    OrderID,
    'Contact customer about pending order'
FROM Orders
WHERE OrderStatus = 'Pending'
  AND OrderDate < DATEADD(DAY, -3, CAST(GETDATE() AS DATE));

