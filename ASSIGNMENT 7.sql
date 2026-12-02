


CREATE DATABASE LogisticsDB;
GO

USE LogisticsDB;
GO

CREATE TABLE Hubs
(
    HubID INT IDENTITY(1,1) PRIMARY KEY,
    HubName VARCHAR(100) NOT NULL,
    City VARCHAR(50) NOT NULL,
    Region VARCHAR(50) NOT NULL
);


CREATE TABLE Carriers
(
    CarrierID INT IDENTITY(1,1) PRIMARY KEY,
    CarrierName VARCHAR(100) NOT NULL,
    Region VARCHAR(50) NOT NULL,
    ContactNumber VARCHAR(15) UNIQUE
);
GO

-- ============================================
-- 4. CUSTOMERS
-- ============================================

CREATE TABLE Customers
(
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    City VARCHAR(50)
);
GO


CREATE TABLE Employees
(
    EmployeeID INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeName VARCHAR(100) NOT NULL,
    Designation VARCHAR(50),
    HubID INT NOT NULL,
    SupervisorID INT NULL,

    CONSTRAINT FK_Employees_Hubs
        FOREIGN KEY (HubID)
        REFERENCES Hubs(HubID),

    CONSTRAINT FK_Employees_Supervisor
        FOREIGN KEY (SupervisorID)
        REFERENCES Employees(EmployeeID)
);


CREATE TABLE Shipments
(
    ShipmentID INT IDENTITY(1,1) PRIMARY KEY,
    TrackingNumber VARCHAR(30) UNIQUE NOT NULL,
    CustomerID INT NOT NULL,
    CarrierID INT NOT NULL,
    OriginHubID INT NOT NULL,
    DestinationHubID INT NOT NULL,
    ShipmentDate DATE NOT NULL,
    ExpectedDeliveryDate DATE NOT NULL,
    ActualDeliveryDate DATE NULL,
    ShipmentStatus VARCHAR(30) NOT NULL,

    CONSTRAINT FK_Shipments_Customers
        FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID),

    CONSTRAINT FK_Shipments_Carriers
        FOREIGN KEY (CarrierID)
        REFERENCES Carriers(CarrierID),

    CONSTRAINT FK_Shipments_OriginHub
        FOREIGN KEY (OriginHubID)
        REFERENCES Hubs(HubID),

    CONSTRAINT FK_Shipments_DestinationHub
        FOREIGN KEY (DestinationHubID)
        REFERENCES Hubs(HubID),

    CONSTRAINT CK_Shipments_Status
        CHECK (ShipmentStatus IN
        ('Booked', 'In Transit', 'Delivered', 'Delayed', 'Cancelled'))
);
GO

-- ============================================
-- 7. DELIVERY EVENTS
-- ============================================

CREATE TABLE DeliveryEvents
(
    EventID INT IDENTITY(1,1) PRIMARY KEY,
    ShipmentID INT NOT NULL,
    HubID INT NOT NULL,
    EventType VARCHAR(50) NOT NULL,
    EventDateTime DATETIME2 NOT NULL,
    EventDescription VARCHAR(200),

    CONSTRAINT FK_Events_Shipments
        FOREIGN KEY (ShipmentID)
        REFERENCES Shipments(ShipmentID),

    CONSTRAINT FK_Events_Hubs
        FOREIGN KEY (HubID)
        REFERENCES Hubs(HubID)
);
GO

CREATE TABLE HubRoutes
(
    RouteID INT IDENTITY(1,1) PRIMARY KEY,
    FromHubID INT NOT NULL,
    ToHubID INT NOT NULL,
    DistanceKM DECIMAL(10,2) NOT NULL,

    CONSTRAINT FK_Routes_FromHub
        FOREIGN KEY (FromHubID)
        REFERENCES Hubs(HubID),

    CONSTRAINT FK_Routes_ToHub
        FOREIGN KEY (ToHubID)
        REFERENCES Hubs(HubID),

    CONSTRAINT CK_Routes_Distance
        CHECK (DistanceKM > 0),

    CONSTRAINT UQ_HubRoute
        UNIQUE (FromHubID, ToHubID)
);
GO


INSERT INTO Hubs (HubName, City, Region)
VALUES
('Central Depot', 'Chennai', 'South'),
('North Hub', 'Delhi', 'North'),
('South Hub', 'Coimbatore', 'South'),
('East Hub', 'Kolkata', 'East'),
('West Hub', 'Mumbai', 'West'),
('Chennai Hub', 'Chennai', 'South'),
('Bangalore Hub', 'Bangalore', 'South'),
('Hyderabad Hub', 'Hyderabad', 'South'),
('Mumbai Hub', 'Mumbai', 'West'),
('Delhi Hub', 'Delhi', 'North');
GO

INSERT INTO Carriers (CarrierName, Region, ContactNumber)
VALUES
('FastTrack Logistics', 'South', '9000000001'),
('BlueDart Express', 'North', '9000000002'),
('SafeShip Cargo', 'East', '9000000003'),
('QuickMove Transport', 'West', '9000000004'),
('SpeedPost Logistics', 'South', '9000000005'),
('Global Freight', 'North', '9000000006'),
('Reliable Couriers', 'East', '9000000007'),
('ExpressWay Cargo', 'West', '9000000008'),
('Swift Delivery', 'South', '9000000009'),
('Prime Logistics', 'North', '9000000010');
GO

INSERT INTO Customers (CustomerName, Email, City)
VALUES
('Arun Kumar', 'arun@gmail.com', 'Chennai'),
('Priya Sharma', 'priya@gmail.com', 'Bangalore'),
('Rahul Verma', 'rahul@gmail.com', 'Mumbai'),
('Sneha Raj', 'sneha@gmail.com', 'Coimbatore'),
('Karthik S', 'karthik@gmail.com', 'Hyderabad'),
('Divya M', 'divya@gmail.com', 'Delhi'),
('Vijay Anand', 'vijay@gmail.com', 'Pune'),
('Meena R', 'meena@gmail.com', 'Kochi'),
('Ajay Kumar', 'ajay@gmail.com', 'Kolkata'),
('Anitha P', 'anitha@gmail.com', 'Chennai');
GO


-- First insert top-level employees

INSERT INTO Employees
(EmployeeName, Designation, HubID, SupervisorID)
VALUES
('Ramesh', 'Regional Manager', 1, NULL),
('Suresh', 'Regional Manager', 2, NULL),
('Mohan', 'Regional Manager', 3, NULL);

-- Then insert employees reporting to them

INSERT INTO Employees
(EmployeeName, Designation, HubID, SupervisorID)
VALUES
('Kumar', 'Hub Manager', 1, 1),
('Priya', 'Delivery Executive', 1, 4),
('Arun', 'Delivery Executive', 2, 2),
('Divya', 'Hub Manager', 3, 3),
('Vijay', 'Delivery Executive', 3, 7),
('Anitha', 'Delivery Executive', 4, 1),
('Meena', 'Delivery Executive', 5, 2);
GO

INSERT INTO Shipments
(
    TrackingNumber,
    CustomerID,
    CarrierID,
    OriginHubID,
    DestinationHubID,
    ShipmentDate,
    ExpectedDeliveryDate,
    ActualDeliveryDate,
    ShipmentStatus
)
VALUES
('TRK1001', 1, 1, 1, 6, '2026-10-01', '2026-10-04', '2026-10-07', 'Delivered'),
('TRK1002', 2, 2, 2, 10, '2026-10-03', '2026-10-06', '2026-10-06', 'Delivered'),
('TRK1003', 3, 4, 5, 9, '2026-10-05', '2026-10-08', '2026-10-12', 'Delivered'),
('TRK1004', 4, 5, 3, 7, '2026-10-10', '2026-10-13', '2026-10-13', 'Delivered'),
('TRK1005', 5, 1, 1, 8, '2026-10-15', '2026-10-18', '2026-10-23', 'Delivered'),
('TRK1006', 6, 6, 2, 10, '2026-11-01', '2026-11-04', '2026-11-05', 'Delivered'),
('TRK1007', 7, 3, 4, 8, '2026-11-03', '2026-11-07', '2026-11-12', 'Delivered'),
('TRK1008', 8, 7, 3, 6, '2026-11-05', '2026-11-09', NULL, 'Delayed'),
('TRK1009', 9, 8, 5, 9, '2026-11-08', '2026-11-12', '2026-11-11', 'Delivered'),
('TRK1010', 10, 9, 1, 7, '2026-11-10', '2026-11-14', NULL, 'In Transit'),
('TRK1011', 1, 1, 1, 6, '2026-11-12', '2026-11-15', '2026-11-19', 'Delivered'),
('TRK1012', 2, 2, 2, 10, '2026-11-14', '2026-11-18', NULL, 'Delayed');
GO

INSERT INTO DeliveryEvents
(ShipmentID, HubID, EventType, EventDateTime, EventDescription)
VALUES
(1, 1, 'Picked Up', '2026-10-01 09:00', 'Shipment collected'),
(1, 6, 'Delivered', '2026-10-07 15:00', 'Delivered to customer'),

(2, 2, 'Picked Up', '2026-10-03 10:00', 'Shipment collected'),
(2, 10, 'Delivered', '2026-10-06 14:00', 'Delivered successfully'),

(3, 5, 'Picked Up', '2026-10-05 11:00', 'Shipment collected'),
(3, 9, 'Delivered', '2026-10-12 16:00', 'Delivery delayed'),

(4, 3, 'Picked Up', '2026-10-10 08:00', 'Shipment collected'),
(4, 7, 'Delivered', '2026-10-13 12:00', 'Delivered successfully'),

(5, 1, 'Picked Up', '2026-10-15 09:00', 'Shipment collected'),
(5, 8, 'Delivered', '2026-10-23 18:00', 'Delivery delayed'),

(6, 2, 'Picked Up', '2026-11-01 10:00', 'Shipment collected'),
(6, 10, 'Delivered', '2026-11-05 13:00', 'Delivered'),

(7, 4, 'Picked Up', '2026-11-03 09:00', 'Shipment collected'),
(7, 8, 'Delivered', '2026-11-12 17:00', 'Delivery delayed'),

(8, 3, 'Picked Up', '2026-11-05 10:00', 'Shipment collected');
GO

INSERT INTO HubRoutes
(FromHubID, ToHubID, DistanceKM)
VALUES
(1, 2, 2200),
(1, 3, 500),
(1, 4, 1600),
(1, 5, 1300),
(2, 10, 250),
(3, 6, 500),
(3, 7, 350),
(4, 8, 1200),
(5, 9, 20),
(7, 8, 570);
GO
SELECT * FROM Hubs;
SELECT * FROM Carriers;
SELECT * FROM Customers;
SELECT * FROM Employees;
SELECT * FROM Shipments;
SELECT * FROM DeliveryEvents;
SELECT * FROM HubRoutes;

--Question 1 – Ten business questions using joins
--1.1 Shipments delayed by more than two days with carrier names
SELECT
    S.ShipmentID,
    S.TrackingNumber,
    C.CarrierName,
    S.ExpectedDeliveryDate,
    S.ActualDeliveryDate,
    DATEDIFF(
        DAY,
        S.ExpectedDeliveryDate,
        S.ActualDeliveryDate
    ) AS DelayDays
FROM Shipments S
INNER JOIN Carriers C
    ON S.CarrierID = C.CarrierID
WHERE S.ActualDeliveryDate IS NOT NULL
  AND DATEDIFF(
        DAY,
        S.ExpectedDeliveryDate,
        S.ActualDeliveryDate
      ) > 2;

--1.2 Find hubs with no outbound shipments

SELECT
    H.HubID,
    H.HubName,
    H.City
FROM Hubs H
LEFT JOIN Shipments S
    ON H.HubID = S.OriginHubID
WHERE S.ShipmentID IS NULL;

--1.3 Display employees and their supervisors

SELECT
    E.EmployeeID,
    E.EmployeeName AS Employee,
    E.Designation,
    M.EmployeeName AS Supervisor
FROM Employees E
LEFT JOIN Employees M
    ON E.SupervisorID = M.EmployeeID;

--1.4 Display shipments with customer, carrier, origin and destination details

SELECT
    S.TrackingNumber,
    C.CustomerName,
    CR.CarrierName,
    H1.HubName AS OriginHub,
    H2.HubName AS DestinationHub
FROM Shipments S
INNER JOIN Customers C
    ON S.CustomerID = C.CustomerID
INNER JOIN Carriers CR
    ON S.CarrierID = CR.CarrierID
INNER JOIN Hubs H1
    ON S.OriginHubID = H1.HubID
INNER JOIN Hubs H2
    ON S.DestinationHubID = H2.HubID;

--1.5 Display all hubs and their shipments, including hubs without shipments

SELECT
    H.HubName,
    S.TrackingNumber,
    S.ShipmentStatus
FROM Hubs H
LEFT JOIN Shipments S
    ON H.HubID = S.OriginHubID
ORDER BY H.HubID;

--1.6 Display all shipments and their delivery events using FULL OUTER JOIN

SELECT
    S.TrackingNumber,
    E.EventType,
    E.EventDateTime,
    E.EventDescription
FROM Shipments S
FULL OUTER JOIN DeliveryEvents E
    ON S.ShipmentID = E.ShipmentID;

--1.7 Find all possible customer-carrier combinations
--Use CROSS JOIN.

SELECT
    C.CustomerName,
    CR.CarrierName
FROM Customers C
CROSS JOIN Carriers CR;


--Question 2 – EXISTS, ANY, ALL and correlated subqueries
--Find carriers whose average delivery delay is greater than the overall average delivery delay.

--2.1 Using EXISTS with a correlated subquery

SELECT
    C.CarrierID,
    C.CarrierName
FROM Carriers C
WHERE EXISTS
(
    SELECT 1
    FROM Shipments S
    WHERE S.CarrierID = C.CarrierID
      AND S.ActualDeliveryDate IS NOT NULL
    GROUP BY S.CarrierID
    HAVING AVG(
        CAST(
            DATEDIFF(
                DAY,
                S.ExpectedDeliveryDate,
                S.ActualDeliveryDate
            ) AS DECIMAL(10,2)
        )
    ) >
    (
        SELECT AVG(
            CAST(
                DATEDIFF(
                    DAY,
                    ExpectedDeliveryDate,
                    ActualDeliveryDate
                ) AS DECIMAL(10,2)
            )
        )
        FROM Shipments
        WHERE ActualDeliveryDate IS NOT NULL
    )
);



--2.2 Using ANY
--ANY returns TRUE if the comparison is true for at least one value returned by the subquery.

--Here, the subquery returns the overall average as one value.

SELECT
    C.CarrierID,
    C.CarrierName
FROM Carriers C
WHERE
(
    SELECT AVG(
        CAST(
            DATEDIFF(
                DAY,
                S.ExpectedDeliveryDate,
                S.ActualDeliveryDate
            ) AS DECIMAL(10,2)
        )
    )
    FROM Shipments S
    WHERE S.CarrierID = C.CarrierID
      AND S.ActualDeliveryDate IS NOT NULL
)
>
ANY
(
    SELECT AVG(
        CAST(
            DATEDIFF(
                DAY,
                ExpectedDeliveryDate,
                ActualDeliveryDate
            ) AS DECIMAL(10,2)
        )
    )
    FROM Shipments
    WHERE ActualDeliveryDate IS NOT NULL
);



-- 2.3 Using ALL
-- ALL returns TRUE only if the comparison is true for every value returned by the subquery.


SELECT
    C.CarrierID,
    C.CarrierName
FROM Carriers C
WHERE
(
    SELECT AVG(
        CAST(
            DATEDIFF(
                DAY,
                S.ExpectedDeliveryDate,
                S.ActualDeliveryDate
            ) AS DECIMAL(10,2)
        )
    )
    FROM Shipments S
    WHERE S.CarrierID = C.CarrierID
      AND S.ActualDeliveryDate IS NOT NULL
)
>
ALL
(
    SELECT AVG(
        CAST(
            DATEDIFF(
                DAY,
                ExpectedDeliveryDate,
                ActualDeliveryDate
            ) AS DECIMAL(10,2)
        )
    )
    FROM Shipments
    WHERE ActualDeliveryDate IS NOT NULL
);

--Question 3 – UNION, INTERSECT and EXCEPT
--Compare the hubs served in October 2026 and November 2026.

--3.1 UNION – Hubs served in either month

SELECT HubID
FROM DeliveryEvents
WHERE EventDateTime >= '2026-10-01'
  AND EventDateTime < '2026-11-01'

UNION

SELECT HubID
FROM DeliveryEvents
WHERE EventDateTime >= '2026-11-01'
  AND EventDateTime < '2026-12-01';



--3.2 INTERSECT – Hubs served in both months

SELECT HubID
FROM DeliveryEvents
WHERE EventDateTime >= '2026-10-01'
  AND EventDateTime < '2026-11-01'

INTERSECT

SELECT HubID
FROM DeliveryEvents
WHERE EventDateTime >= '2026-11-01'
  AND EventDateTime < '2026-12-01';



--3.3 EXCEPT – Hubs served in October but not November

SELECT HubID
FROM DeliveryEvents
WHERE EventDateTime >= '2026-10-01'
  AND EventDateTime < '2026-11-01'

EXCEPT

SELECT HubID
FROM DeliveryEvents
WHERE EventDateTime >= '2026-11-01'
  AND EventDateTime < '2026-12-01';



--3.4 Display hub names instead of IDs

SELECT
    H.HubName,
    H.City
FROM Hubs H
WHERE H.HubID IN
(
    SELECT HubID
    FROM DeliveryEvents
    WHERE EventDateTime >= '2026-10-01'
      AND EventDateTime < '2026-11-01'

    INTERSECT

    SELECT HubID
    FROM DeliveryEvents
    WHERE EventDateTime >= '2026-11-01'
      AND EventDateTime < '2026-12-01'
);


-- Question 4 – Carrier performance using RANK, DENSE_RANK and NTILE
--Rank carriers within each region based on their average delivery delay.

WITH CarrierPerformance AS
(
    SELECT
        C.CarrierID,
        C.CarrierName,
        C.Region,
        COUNT(S.ShipmentID) AS TotalShipments,
        AVG(
            CAST(
                DATEDIFF(
                    DAY,
                    S.ExpectedDeliveryDate,
                    S.ActualDeliveryDate
                ) AS DECIMAL(10,2)
            )
        ) AS AverageDelay
    FROM Carriers C
    INNER JOIN Shipments S
        ON C.CarrierID = S.CarrierID
    WHERE S.ActualDeliveryDate IS NOT NULL
    GROUP BY
        C.CarrierID,
        C.CarrierName,
        C.Region
)
SELECT
    CarrierName,
    Region,
    TotalShipments,
    AverageDelay,

    RANK() OVER
    (
        PARTITION BY Region
        ORDER BY AverageDelay
    ) AS CarrierRank,

    DENSE_RANK() OVER
    (
        PARTITION BY Region
        ORDER BY AverageDelay
    ) AS DenseCarrierRank,

    NTILE(4) OVER
    (
        PARTITION BY Region
        ORDER BY AverageDelay
    ) AS PerformanceQuartile

FROM CarrierPerformance
ORDER BY Region, AverageDelay;



--RANK()	Skips the next rank when there is a tie
--DENSE_RANK()	Does not skip ranks after a tie
--NTILE(4)	Divides rows into four groups, as evenly as possible

--PARTITION BY Region restarts ranking for each region.


































-- Question 5 – Recursive CTE and three earlier queries rewritten as CTEs
--5.1 Recursive CTE – Full route chain from Central Depot


WITH RouteCTE AS
(
    -- Anchor member: starting hub
    SELECT
        H.HubID,
        H.HubName,
        CAST(H.HubName AS VARCHAR(MAX)) AS RoutePath,
        0 AS RouteLevel,
        CAST(
            '/' + CAST(H.HubID AS VARCHAR(10)) + '/'
            AS VARCHAR(MAX)
        ) AS VisitedHubs
    FROM Hubs H
    WHERE H.HubID = 1

    UNION ALL

    -- Recursive member: next connected hub
    SELECT
        H.HubID,
        H.HubName,
        CAST(
            R.RoutePath + ' -> ' + H.HubName
            AS VARCHAR(MAX)
        ),
        R.RouteLevel + 1,
        CAST(
            R.VisitedHubs
            + CAST(H.HubID AS VARCHAR(10)) + '/'
            AS VARCHAR(MAX)
        )
    FROM RouteCTE R
    INNER JOIN HubRoutes HR
        ON R.HubID = HR.FromHubID
    INNER JOIN Hubs H
        ON HR.ToHubID = H.HubID
    WHERE R.VisitedHubs NOT LIKE
        '%/' + CAST(H.HubID AS VARCHAR(10)) + '/%'
)
SELECT
    HubID,
    HubName,
    RoutePath,
    RouteLevel
FROM RouteCTE
ORDER BY RouteLevel, HubID
OPTION (MAXRECURSION 100);




--5.2 Rewrite delayed shipments query using CTE

WITH DelayedShipments AS
(
    SELECT
        ShipmentID,
        TrackingNumber,
        CarrierID,
        ExpectedDeliveryDate,
        ActualDeliveryDate,
        DATEDIFF(
            DAY,
            ExpectedDeliveryDate,
            ActualDeliveryDate
        ) AS DelayDays
    FROM Shipments
    WHERE ActualDeliveryDate IS NOT NULL
)
SELECT
    D.TrackingNumber,
    C.CarrierName,
    D.DelayDays
FROM DelayedShipments D
INNER JOIN Carriers C
    ON D.CarrierID = C.CarrierID
WHERE D.DelayDays > 2;



--5.3 Rewrite hubs with no outbound shipments using CTE

WITH OutboundHubs AS
(
    SELECT DISTINCT OriginHubID
    FROM Shipments
)
SELECT
    H.HubID,
    H.HubName,
    H.City
FROM Hubs H
LEFT JOIN OutboundHubs O
    ON H.HubID = O.OriginHubID
WHERE O.OriginHubID IS NULL;



--5.4 Rewrite carrier performance using CTE

WITH CarrierStats AS
(
    SELECT
        CarrierID,
        COUNT(*) AS TotalShipments,
        AVG(
            CAST(
                DATEDIFF(
                    DAY,
                    ExpectedDeliveryDate,
                    ActualDeliveryDate
                ) AS DECIMAL(10,2)
            )
        ) AS AverageDelay
    FROM Shipments
    WHERE ActualDeliveryDate IS NOT NULL
    GROUP BY CarrierID
)
SELECT
    C.CarrierName,
    CS.TotalShipments,
    CS.AverageDelay
FROM CarrierStats CS
INNER JOIN Carriers C
    ON CS.CarrierID = C.CarrierID
WHERE CS.AverageDelay >
(
    SELECT AVG(AverageDelay)
    FROM CarrierStats
);


--Question 6 – SUM() OVER, LAG() and LEAD()
--Window functions calculate values across related rows without combining them into one row.
--6.1 SUM() OVER – Cumulative shipment count per customer

SELECT
    C.CustomerName,
    S.TrackingNumber,
    S.ShipmentDate,

    COUNT(*) OVER
    (
        PARTITION BY S.CustomerID
        ORDER BY S.ShipmentDate, S.ShipmentID
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS CumulativeShipments

FROM Shipments S
INNER JOIN Customers C
    ON S.CustomerID = C.CustomerID
ORDER BY C.CustomerName, S.ShipmentDate;



--6.2 SUM() OVER – Total shipments handled by each carrier

SELECT
    S.TrackingNumber,
    C.CarrierName,
    COUNT(*) OVER
    (
        PARTITION BY S.CarrierID
    ) AS TotalShipmentsByCarrier
FROM Shipments S
INNER JOIN Carriers C
    ON S.CarrierID = C.CarrierID;



--6.3 LAG() – Find the previous shipment date

SELECT
    TrackingNumber,
    CustomerID,
    ShipmentDate,

    LAG(ShipmentDate, 1) OVER
    (
        PARTITION BY CustomerID
        ORDER BY ShipmentDate
    ) AS PreviousShipmentDate

FROM Shipments;



--6.4 LEAD() – Find the next shipment date

SELECT
    TrackingNumber,
    CustomerID,
    ShipmentDate,

    LEAD(ShipmentDate, 1) OVER
    (
        PARTITION BY CustomerID
        ORDER BY ShipmentDate
    ) AS NextShipmentDate

FROM Shipments;



--Question 7 – FIRST_VALUE()
--Find the best-performing carrier in each region based on the lowest average delivery delay.

WITH CarrierPerformance AS
(
    SELECT
        C.CarrierID,
        C.CarrierName,
        C.Region,

        AVG(
            CAST(
                DATEDIFF(
                    DAY,
                    S.ExpectedDeliveryDate,
                    S.ActualDeliveryDate
                ) AS DECIMAL(10,2)
            )
        ) AS AverageDelay

    FROM Carriers C
    INNER JOIN Shipments S
        ON C.CarrierID = S.CarrierID
    WHERE S.ActualDeliveryDate IS NOT NULL
    GROUP BY
        C.CarrierID,
        C.CarrierName,
        C.Region
)
SELECT
    CarrierName,
    Region,
    AverageDelay,

    FIRST_VALUE(CarrierName) OVER
    (
        PARTITION BY Region
        ORDER BY AverageDelay
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND UNBOUNDED FOLLOWING
    ) AS BestCarrierInRegion

FROM CarrierPerformance
ORDER BY Region, AverageDelay;


--FIRST_VALUE() returns the first value in the ordered window.

--Question 8 – LAG() with GROUPING SETS
--Business requirement: Generate monthly shipment summaries for carriers and compare each month's shipment count with the previous month.
GROUPING SETS
SELECT
    C.CarrierName,
    YEAR(S.ShipmentDate) AS SalesYear,
    MONTH(S.ShipmentDate) AS SalesMonth,

    COUNT(S.ShipmentID) AS TotalShipments,

    GROUPING(C.CarrierName) AS IsCarrierTotal,
    GROUPING(YEAR(S.ShipmentDate)) AS IsYearTotal,
    GROUPING(MONTH(S.ShipmentDate)) AS IsMonthTotal

FROM Shipments S
INNER JOIN Carriers C
    ON S.CarrierID = C.CarrierID

GROUP BY GROUPING SETS
(
    (C.CarrierName, YEAR(S.ShipmentDate), MONTH(S.ShipmentDate)),
    (C.CarrierName),
    ()
)
ORDER BY
    C.CarrierName,
    SalesYear,
    SalesMonth;


--DEAD LOCK
begin transaction
update products
set stock=stock-1
where ProductId=1
--delay
waitfor delay '00:00:10'
update products
set stock=stock-1
where ProductId=2
commit
 