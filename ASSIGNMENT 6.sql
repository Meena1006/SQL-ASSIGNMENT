

CREATE DATABASE AssignmentSixDb;
GO

USE AssignmentSixDb;
GO


CREATE TABLE Customers
(
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Email VARCHAR(150) UNIQUE NOT NULL,
    Phone VARCHAR(15) UNIQUE NOT NULL,
    City VARCHAR(50) NOT NULL,
    RegistrationDate DATE DEFAULT GETDATE()
);
GO


CREATE TABLE Products
(
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    Category VARCHAR(50) NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    StockQuantity INT NOT NULL DEFAULT 0,

    CONSTRAINT CK_Products_UnitPrice
        CHECK (UnitPrice >= 0),

    CONSTRAINT CK_Products_Stock
        CHECK (StockQuantity >= 0)
);
GO


CREATE TABLE Orders
(
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderDate DATE NOT NULL DEFAULT GETDATE(),
    OrderStatus VARCHAR(20) NOT NULL DEFAULT 'Pending',

    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID),

    CONSTRAINT CK_Orders_Status
        CHECK (OrderStatus IN
        ('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled'))
);
GO

CREATE TABLE Order_Items
(
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,

    LineTotal AS (Quantity * UnitPrice) PERSISTED,

    CONSTRAINT FK_OrderItems_Orders
        FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID)
        ON DELETE CASCADE,

    CONSTRAINT FK_OrderItems_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT CK_OrderItems_Quantity
        CHECK (Quantity > 0),

    CONSTRAINT CK_OrderItems_UnitPrice
        CHECK (UnitPrice >= 0)
);
GO



-- ============================================
-- 1. INSERT 10 CUSTOMERS
-- ============================================

INSERT INTO Customers
(CustomerName, Email, Phone, City)
VALUES
('Arun Kumar', 'arun@gmail.com', '9876500001', 'Chennai'),
('Priya Sharma', 'priya@gmail.com', '9876500002', 'Bangalore'),
('Rahul Verma', 'rahul@gmail.com', '9876500003', 'Mumbai'),
('Sneha Raj', 'sneha@gmail.com', '9876500004', 'Coimbatore'),
('Karthik S', 'karthik@gmail.com', '9876500005', 'Chennai'),
('Divya M', 'divya@gmail.com', '9876500006', 'Hyderabad'),
('Vijay Anand', 'vijay@gmail.com', '9876500007', 'Pune'),
('Meena R', 'meena@gmail.com', '9876500008', 'Madurai'),
('Ajay Kumar', 'ajay@gmail.com', '9876500009', 'Delhi'),
('Anitha P', 'anitha@gmail.com', '9876500010', 'Kochi');
GO

-- ============================================
-- 2. INSERT 10 PRODUCTS
-- ============================================

INSERT INTO Products
(ProductName, Category, UnitPrice, StockQuantity)
VALUES
('Laptop', 'Electronics', 55000.00, 25),
('Smartphone', 'Electronics', 25000.00, 40),
('Wireless Mouse', 'Accessories', 800.00, 100),
('Keyboard', 'Accessories', 1500.00, 75),
('Office Chair', 'Furniture', 6500.00, 20),
('Study Table', 'Furniture', 8500.00, 15),
('Headphones', 'Electronics', 2000.00, 60),
('Monitor', 'Electronics', 12000.00, 30),
('USB Drive', 'Accessories', 600.00, 120),
('Printer', 'Electronics', 9500.00, 18);
GO

-- ============================================
-- 3. INSERT 10 ORDERS
-- ============================================

INSERT INTO Orders
(CustomerID, OrderDate, OrderStatus)
VALUES
(1, '2026-09-05', 'Delivered'),
(2, '2026-09-12', 'Delivered'),
(3, '2026-09-20', 'Shipped'),
(4, '2026-10-02', 'Delivered'),
(5, '2026-10-10', 'Processing'),
(6, '2026-10-18', 'Delivered'),
(7, '2026-11-01', 'Delivered'),
(8, '2026-11-05', 'Shipped'),
(9, '2026-11-12', 'Processing'),
(10, '2026-11-18', 'Pending');
GO

-- ============================================
-- 4. INSERT 10 ORDER ITEMS
-- ============================================

INSERT INTO Order_Items
(OrderID, ProductID, Quantity, UnitPrice)
VALUES
(1, 1, 1, 55000.00),
(2, 3, 2, 800.00),
(3, 2, 1, 25000.00),
(4, 5, 2, 6500.00),
(5, 4, 3, 1500.00),
(6, 7, 2, 2000.00),
(7, 8, 1, 12000.00),
(8, 9, 5, 600.00),
(9, 10, 1, 9500.00),
(10, 6, 1, 8500.00);
GO

-- 1.1 Top 5 Products by Revenue (Revenue = Quantity * UnitPrice)
select top 5 P.ProductID, P.ProductName, sum(OI.Quantity) as TotalSold, sum(OI.LineTotal) as TotalRevenue
from Products P
inner join
Order_Items OI
On P.ProductID = OI.ProductID
inner join
Orders O
on OI.OrderID = O.OrderID
where O.OrderStatus <> 'Cancelled'
GROUP BY P.ProductID, P.ProductName
ORDER BY TotalRevenue DESC;

-- Month-wise sales
select * from Orders;


SELECT
    YEAR(O.OrderDate) AS SalesYear,
    MONTH(O.OrderDate) AS SalesMonth,
    DATENAME(MONTH, O.OrderDate) AS MonthName,
    SUM(OI.LineTotal) AS TotalRevenue,
    COUNT(DISTINCT O.OrderID) AS TotalOrders
FROM Orders O
INNER JOIN Order_Items OI
    ON O.OrderID = OI.OrderID
WHERE O.OrderStatus <> 'Cancelled'
GROUP BY
    YEAR(O.OrderDate),
    MONTH(O.OrderDate),
    DATENAME(MONTH, O.OrderDate)
ORDER BY SalesYear, SalesMonth;

--Customers with more than 3 orders

SELECT
    C.CustomerID,
    C.CustomerName,
    COUNT(O.OrderID) AS TotalOrders
FROM Customers C
INNER JOIN Orders O
    ON C.CustomerID = O.CustomerID
GROUP BY C.CustomerID, C.CustomerName
HAVING COUNT(O.OrderID) > 3;

--1.4 Average basket value per city, Average basket value = Total order value / Number of orders.


SELECT
    C.City,
    COUNT(DISTINCT O.OrderID) AS TotalOrders,
    ROUND(
        SUM(OI.LineTotal) * 1.0 /
        COUNT(DISTINCT O.OrderID), 1
    ) AS AverageBasketValue
FROM Customers C
INNER JOIN Orders O
    ON C.CustomerID = O.CustomerID
INNER JOIN Order_Items OI
    ON O.OrderID = OI.OrderID
WHERE O.OrderStatus <> 'Cancelled'
GROUP BY C.City
ORDER BY AverageBasketValue DESC;

--1.5 Orders without payment (LEFT JOIN)
select * from Orders;
select * from Order_Items; -- just imagin we have payment table aswell

--SELECT
--    O.OrderID,
--    C.CustomerName,
--    O.OrderDate,
 --  O.OrderStatus
--FROM Orders O
--INNER JOIN Customers C
--    ON O.CustomerID = C.CustomerID
--LEFT JOIN Payments P
--    ON O.OrderID = P.OrderID
--WHERE P.PaymentID IS NULL;


--1.6 Customers with no orders

SELECT
    C.CustomerID,
    C.CustomerName,
    C.Email,
    C.City
FROM Customers C
LEFT JOIN Orders O
    ON C.CustomerID = O.CustomerID
WHERE O.OrderID IS NULL;

--1.7 Category revenue share

SELECT
    P.Category,
    SUM(OI.LineTotal) AS CategoryRevenue,
    ROUND(
        SUM(OI.LineTotal) * 100.0 /
        NULLIF(
            (SELECT SUM(OI2.LineTotal)
             FROM Order_Items OI2
             INNER JOIN Orders O2
                 ON OI2.OrderID = O2.OrderID
             WHERE O2.OrderStatus <> 'Cancelled'),
            0
        ),
        2
    ) AS RevenuePercentage
FROM Products P
INNER JOIN Order_Items OI
    ON P.ProductID = OI.ProductID
INNER JOIN Orders O
    ON OI.OrderID = O.OrderID
WHERE O.OrderStatus <> 'Cancelled'
GROUP BY P.Category
ORDER BY CategoryRevenue DESC;


-- 1.8 Day with the highest sales

SELECT TOP 1
    O.OrderDate,
    SUM(OI.LineTotal) AS TotalSales
FROM Orders O
INNER JOIN Order_Items OI
    ON O.OrderID = OI.OrderID
WHERE O.OrderStatus <> 'Cancelled'
GROUP BY O.OrderDate
ORDER BY TotalSales DESC;

-- 2. String, date, and mathematical functions

SELECT
    C.CustomerID,
    UPPER(C.CustomerName) AS CustomerName,
    CONCAT(C.CustomerName, ' - ', C.City) AS CustomerDetails,
    C.Email,
    FORMAT(C.RegistrationDate, 'dd-MMM-yyyy') AS RegistrationDate,
    DATEDIFF(DAY, C.RegistrationDate, GETDATE()) AS DaysSinceRegistration,
    ROUND(AVG(OI.LineTotal), 2) AS AverageItemValue
FROM Customers C
LEFT JOIN Orders O
    ON C.CustomerID = O.CustomerID
LEFT JOIN Order_Items OI
    ON O.OrderID = OI.OrderID
GROUP BY
    C.CustomerID,
    C.CustomerName,
    C.City,
    C.Email,
    C.RegistrationDate
ORDER BY C.CustomerID;

-- 3. REGEXP_LIKE and REGEXP_REPLACE
-- 3.1 Find customers with invalid email formats

SELECT
    CustomerID,
    CustomerName,
    Email
FROM Customers
WHERE REGEXP_LIKE(
    Email,
    '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
);
--3.2  REGEXP_REPLACE to clean them.

SELECT
    CustomerID,
    CustomerName,
    Phone AS OriginalPhone,
    REGEXP_REPLACE(Phone, '[^0-9]', '') AS CleanedPhone
FROM Customers;



-- 4. Demonstrate NULL behaviour in COUNT(*) , COUNT(column), and AVG()


SELECT
    COUNT(*) AS TotalRows,
    COUNT(Salary) AS EmployeesWithSalary,
    AVG(Salary) AS AverageSalary
FROM NullPractice;


--COUNT(*) counts all rows, including rows containing NULL.
--COUNT(Salary) counts only non-NULL salary values.
--AVG(Salary) ignores NULL values while calculating the average.


--5.	Document the expected result set for each query.




















--5. Use DATEADD, DATEDIFF, and CASE
--5.1 DATEADD – Calculate an expected delivery date

SELECT
    OrderID,
    OrderDate,
    DATEADD(DAY, 5, OrderDate) AS ExpectedDeliveryDate
FROM Orders;



--5.2 DATEDIFF – Calculate order age

SELECT
    OrderID,
    OrderDate,
    DATEDIFF(DAY, OrderDate, GETDATE()) AS DaysSinceOrder
FROM Orders;

--5.3 CASE – Classify order values

SELECT
    O.OrderID,
    C.CustomerName,
    SUM(OI.LineTotal) AS OrderValue,
    CASE
        WHEN SUM(OI.LineTotal) >= 30000 THEN 'High Value'
        WHEN SUM(OI.LineTotal) >= 10000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS OrderCategory
FROM Orders O
INNER JOIN Customers C
    ON O.CustomerID = C.CustomerID
INNER JOIN Order_Items OI
    ON O.OrderID = OI.OrderID
GROUP BY O.OrderID, C.CustomerName;

















-- 6. Native JSON, JSON_VALUE, and OPENJSON

-- Add a JSON storage column
ALTER TABLE Customers
ADD CustomerDetails NVARCHAR(MAX);
GO

-- Insert JSON documents for customers
UPDATE Customers
SET CustomerDetails =
N'{
    "membership": "Gold",
    "preferredCategory": "Electronics",
    "notifications": true,
    "loyaltyPoints": 500
}'
WHERE CustomerID = 1;

UPDATE Customers
SET CustomerDetails =
N'{
    "membership": "Silver",
    "preferredCategory": "Furniture",
    "notifications": false,
    "loyaltyPoints": 250
}'
WHERE CustomerID = 2;
GO

--6.1 JSON_VALUE – Extract a scalar value
select * from Customers;
SELECT
    CustomerID,
    CustomerName,
    JSON_VALUE(CustomerDetails, '$.membership') AS Membership,
    JSON_VALUE(CustomerDetails, '$.preferredCategory') AS PreferredCategory,
    JSON_VALUE(CustomerDetails, '$.loyaltyPoints') AS LoyaltyPoints
FROM Customers
WHERE CustomerDetails IS NOT NULL;

--6.2 OPENJSON – Convert JSON properties into rows

SELECT
    C.CustomerName,
    J.[key] AS PropertyName,
    J.value AS PropertyValue,
    J.type AS DataType
FROM Customers C
CROSS APPLY OPENJSON(C.CustomerDetails) J
WHERE C.CustomerDetails IS NOT NULL;

-- 7. GROUP BY with HAVING
-- Find product categories whose total revenue is greater than ₹10,000.

SELECT
    P.Category,
    SUM(OI.LineTotal) AS TotalRevenue,
    COUNT(DISTINCT O.OrderID) AS TotalOrders
FROM Products P
INNER JOIN Order_Items OI
    ON P.ProductID = OI.ProductID
INNER JOIN Orders O
    ON OI.OrderID = O.OrderID
WHERE O.OrderStatus <> 'Cancelled'
GROUP BY P.Category
HAVING SUM(OI.LineTotal) > 10000
ORDER BY TotalRevenue DESC;


-- 8. Demonstrate INNER, LEFT, RIGHT, FULL, and CROSS JOIN
-- 8.1 INNER JOIN
-- Returns only matching customers and orders.

SELECT
    C.CustomerName,
    O.OrderID,
    O.OrderDate
FROM Customers C
INNER JOIN Orders O
    ON C.CustomerID = O.CustomerID;



--8.2 LEFT JOIN
--Returns all customers, including customers without orders.

SELECT
    C.CustomerName,
    O.OrderID
FROM Customers C
LEFT JOIN Orders O
    ON C.CustomerID = O.CustomerID;



--8.3 RIGHT JOIN
--Returns all orders and their matching customers. All orders currently have customers because of the foreign key.

SELECT
    C.CustomerName,
    O.OrderID,
    O.OrderDate
FROM Customers C
RIGHT JOIN Orders O
    ON C.CustomerID = O.CustomerID;



--8.4 FULL OUTER JOIN
--Returns all customers and all orders, including unmatched records on either side.

SELECT
    C.CustomerName,
    O.OrderID,
    O.OrderDate
FROM Customers C
FULL OUTER JOIN Orders O
    ON C.CustomerID = O.CustomerID;



--8.5 CROSS JOIN
--Returns every possible combination of customers and products.

SELECT
    C.CustomerName,
    P.ProductName,
    P.UnitPrice
FROM Customers C
CROSS JOIN Products P;

--9.2 REGEXP_COUNT – Count matching patterns
--Count the number of digits in each phone number.

SELECT
    CustomerName,
    Phone,
    REGEXP_COUNT(Phone, '[0-9]') AS DigitCount
FROM Customers;

-- 10. Fuzzy string matching
-- Fuzzy matching helps identify similar strings even when they are not exactly equal.
-- SQL Server provides SOUNDEX() and DIFFERENCE() for phonetic comparison.
--10.1 SOUNDEX

SELECT
    CustomerName,
    SOUNDEX(CustomerName) AS SoundexCode
FROM Customers;



--10.2 DIFFERENCE
--Compare customer names with a search term.

SELECT
    CustomerName,
    DIFFERENCE(CustomerName, 'Arun Kumar') AS SimilarityScore
FROM Customers
ORDER BY SimilarityScore DESC;



--DIFFERENCE() returns a score from 0 to 4:
--- 0 – low phonetic similarity.
-- 4 – high phonetic similarity.

--10.3 Find potentially similar customer names

SELECT
    C1.CustomerName AS Customer1,
    C2.CustomerName AS Customer2,
    DIFFERENCE(C1.CustomerName, C2.CustomerName) AS SimilarityScore
FROM Customers C1
INNER JOIN Customers C2
    ON C1.CustomerID < C2.CustomerID
WHERE DIFFERENCE(C1.CustomerName, C2.CustomerName) >= 3
ORDER BY SimilarityScore DESC;

--11. NULL behaviour in SUM and AVG with ISNULL and COALESCE

--11.1 Observe NULL behaviour

SELECT
    COUNT(*) AS TotalRows,
    COUNT(Salary) AS NonNullSalaryCount,
    SUM(Salary) AS TotalSalary,
    AVG(Salary) AS AverageSalary
FROM NullPractice;



--11.2 Correct NULL values using ISNULL

SELECT
    SUM(ISNULL(Salary, 0)) AS TotalSalary,
    AVG(ISNULL(Salary, 0)) AS AverageIncludingMissingAsZero
FROM NullPractice;



--11.3 Correct NULL values using COALESCE

SELECT
    SUM(COALESCE(Salary, 0)) AS TotalSalary,
    AVG(COALESCE(Salary, 0)) AS AverageIncludingMissingAsZero
FROM NullPractice;



--Expected comparison
--Calculation	Result
--SUM(Salary)	120000
--AVG(Salary)	40000
--AVG(ISNULL(Salary,0))	24000
--AVG(COALESCE(Salary,0))	24000

--Important: Replacing NULL with zero changes the meaning of the average. Use it only when a missing salary should genuinely be treated as zero.
--- ISNULL() – replaces NULL with a specified value.
--- COALESCE() – returns the first non-NULL expression from its arguments.

--12. JOIN + GROUP BY + Aggregate function


SELECT
    C.CustomerID,
    C.CustomerName,
    C.City,
    COUNT(DISTINCT O.OrderID) AS TotalOrders,
    SUM(OI.Quantity) AS TotalUnitsPurchased,
    SUM(OI.LineTotal) AS TotalAmountSpent,
    ROUND(AVG(OI.LineTotal), 2) AS AverageItemValue
FROM Customers C
INNER JOIN Orders O
    ON C.CustomerID = O.CustomerID
INNER JOIN Order_Items OI
    ON O.OrderID = OI.OrderID
WHERE O.OrderStatus <> 'Cancelled'
GROUP BY
    C.CustomerID,
    C.CustomerName,
    C.City
HAVING SUM(OI.LineTotal) > 1000
ORDER BY TotalAmountSpent DESC;