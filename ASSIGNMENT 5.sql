--CREATE DATABASE AssignmentFiveDb;
--GO
USE AssignmentFiveDb;
GO

DROP TABLE IF EXISTS dbo.PurchaseOrderLines;
DROP TABLE IF EXISTS dbo.PurchaseOrders;
DROP TABLE IF EXISTS dbo.SupplierFeed;
DROP TABLE IF EXISTS dbo.Inventory;
DROP TABLE IF EXISTS dbo.Warehouses;
DROP TABLE IF EXISTS dbo.Products;
DROP TABLE IF EXISTS dbo.Suppliers;
DROP TABLE IF EXISTS dbo.Categories;
DROP SEQUENCE IF EXISTS dbo.PurchaseOrderNumberSequence;
GO

CREATE TABLE dbo.Categories(
 CategoryID INT IDENTITY(1,1) PRIMARY KEY,
 CategoryName NVARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE dbo.Suppliers(
 SupplierID INT IDENTITY(1,1) PRIMARY KEY,
 SupplierCode VARCHAR(20) NOT NULL UNIQUE,
 SupplierName NVARCHAR(120) NOT NULL,
 SupplierPhone VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE dbo.Products(
 ProductID INT IDENTITY(1,1) PRIMARY KEY,
 SKU VARCHAR(30) NOT NULL UNIQUE,
 ProductName NVARCHAR(120) NOT NULL,
 CategoryID INT NOT NULL,
 CONSTRAINT FK_Products_Categories FOREIGN KEY(CategoryID)
   REFERENCES dbo.Categories(CategoryID)
   ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE dbo.Warehouses(
 WarehouseID INT IDENTITY(1,1) PRIMARY KEY,
 WarehouseCode VARCHAR(20) NOT NULL UNIQUE,
 WarehouseName NVARCHAR(100) NOT NULL
);

CREATE TABLE dbo.Inventory(
 InventoryID INT IDENTITY(1,1) PRIMARY KEY,
 ProductID INT NOT NULL,
 SupplierID INT NOT NULL,
 WarehouseID INT NOT NULL,
 Quantity INT NOT NULL CONSTRAINT DF_Inventory_Quantity DEFAULT(0),
 ReorderLevel INT NOT NULL CONSTRAINT DF_Inventory_Reorder DEFAULT(5),
 LastUpdated DATETIME2(0) NOT NULL CONSTRAINT DF_Inventory_Updated DEFAULT(SYSDATETIME()),
 CONSTRAINT UQ_Inventory_Product_Warehouse UNIQUE(ProductID,WarehouseID),
 CONSTRAINT CK_Inventory_Quantity CHECK(Quantity >= 0),
 CONSTRAINT CK_Inventory_Reorder CHECK(ReorderLevel >= 0),
 CONSTRAINT FK_Inventory_Product FOREIGN KEY(ProductID)
   REFERENCES dbo.Products(ProductID) ON UPDATE CASCADE ON DELETE NO ACTION,
 CONSTRAINT FK_Inventory_Supplier FOREIGN KEY(SupplierID)
   REFERENCES dbo.Suppliers(SupplierID) ON UPDATE CASCADE ON DELETE NO ACTION,
 CONSTRAINT FK_Inventory_Warehouse FOREIGN KEY(WarehouseID)
   REFERENCES dbo.Warehouses(WarehouseID) ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE SEQUENCE dbo.PurchaseOrderNumberSequence
 AS BIGINT START WITH 50001 INCREMENT BY 1 NO CYCLE CACHE 20;

CREATE TABLE dbo.PurchaseOrders(
 PurchaseOrderID INT IDENTITY(1,1) PRIMARY KEY,
 PONumber BIGINT NOT NULL
   CONSTRAINT DF_PO_Number DEFAULT(NEXT VALUE FOR dbo.PurchaseOrderNumberSequence),
 SupplierID INT NOT NULL,
 OrderDate DATE NOT NULL CONSTRAINT DF_PO_Date DEFAULT(CONVERT(date,SYSDATETIME())),
 POStatus VARCHAR(20) NOT NULL CONSTRAINT DF_PO_Status DEFAULT('Draft'),
 CONSTRAINT UQ_PO_Number UNIQUE(PONumber),
 CONSTRAINT CK_PO_Status CHECK(POStatus IN('Draft','Approved','Received','Cancelled')),
 CONSTRAINT FK_PO_Supplier FOREIGN KEY(SupplierID)
   REFERENCES dbo.Suppliers(SupplierID) ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE dbo.PurchaseOrderLines(
 POLineID INT IDENTITY(1,1) PRIMARY KEY,
 PurchaseOrderID INT NOT NULL,
 ProductID INT NOT NULL,
 OrderedQuantity INT NOT NULL,
 UnitCost DECIMAL(12,2) NOT NULL CONSTRAINT DF_POL_UnitCost DEFAULT(0),
 CONSTRAINT UQ_POL_PO_Product UNIQUE(PurchaseOrderID,ProductID),
 CONSTRAINT CK_POL_Quantity CHECK(OrderedQuantity > 0),
 CONSTRAINT CK_POL_Cost CHECK(UnitCost >= 0),
 CONSTRAINT FK_POL_PO FOREIGN KEY(PurchaseOrderID)
   REFERENCES dbo.PurchaseOrders(PurchaseOrderID) ON UPDATE CASCADE ON DELETE CASCADE,
 CONSTRAINT FK_POL_Product FOREIGN KEY(ProductID)
   REFERENCES dbo.Products(ProductID) ON UPDATE CASCADE ON DELETE NO ACTION
);

-- Staging table uses business/natural keys from supplier's file.
CREATE TABLE dbo.SupplierFeed(
 FeedID INT IDENTITY(1,1) PRIMARY KEY,
 SKU VARCHAR(30) NOT NULL,
 SupplierCode VARCHAR(20) NOT NULL,
 WarehouseCode VARCHAR(20) NOT NULL,
 FeedQuantity INT NOT NULL,
 FeedReorderLevel INT NOT NULL,
 FeedReceivedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Feed_Date DEFAULT(SYSDATETIME()),
 CONSTRAINT UQ_Feed_SKU_Warehouse UNIQUE(SKU,WarehouseCode),
 CONSTRAINT CK_Feed_Quantity CHECK(FeedQuantity >= 0),
 CONSTRAINT CK_Feed_Reorder CHECK(FeedReorderLevel >= 0)
);
GO

-- At least 10 rows in every table
insert dbo.Categories(CategoryName) values 
(N'Electronics'),(N'Furniture'),(N'Office Supplies'),(N'Home Appliances'),
(N'Sports'),(N'Clothing'),(N'Footwear'),(N'Books'),(N'Toys'),(N'Kitchen');

select * from dbo.Categories;


INSERT dbo.Suppliers(SupplierCode,SupplierName,SupplierPhone) VALUES
('SUP001',N'Alpha Distributors','9000000001'),
('SUP002',N'Bright Wholesale','9000000002'),
('SUP003',N'City Supply Co','9000000003'),
('SUP004',N'Delta Traders','9000000004'),
('SUP005',N'Everest Suppliers','9000000005'),
('SUP006',N'First Choice Ltd','9000000006'),
('SUP007',N'Global Goods','9000000007'),
('SUP008',N'Harbor Merchants','9000000008'),
('SUP009',N'Ideal Retail Supply','9000000009'),
('SUP010',N'Jupiter Distributors','9000000010');

INSERT dbo.Products(SKU,ProductName,CategoryID) VALUES
('SKU1001',N'Laptop',1),('SKU1002',N'Office Chair',2),
('SKU1003',N'Notebook Pack',3),('SKU1004',N'Microwave Oven',4),
('SKU1005',N'Football',5),('SKU1006',N'Cotton T-Shirt',6),
('SKU1007',N'Running Shoes',7),('SKU1008',N'SQL Server Guide',8),
('SKU1009',N'Building Blocks',9),('SKU1010',N'Cookware Set',10);

INSERT dbo.Warehouses(WarehouseCode,WarehouseName) VALUES
('WH01',N'Chennai Central'),('WH02',N'Chennai North'),
('WH03',N'Coimbatore'),('WH04',N'Bengaluru'),('WH05',N'Hyderabad'),
('WH06',N'Mumbai'),('WH07',N'Pune'),('WH08',N'Delhi'),
('WH09',N'Kochi'),('WH10',N'Madurai');

INSERT dbo.Inventory(ProductID,SupplierID,WarehouseID,Quantity,ReorderLevel) VALUES
(1,1,1,25,5),(2,2,1,40,8),(3,3,2,100,20),(4,4,3,12,4),
(5,5,4,30,6),(6,6,5,55,10),(7,7,6,18,5),(8,8,7,70,15),
(9,9,8,45,10),(10,10,9,22,5);


INSERT dbo.PurchaseOrders(SupplierID,OrderDate,POStatus) VALUES
(1,'2026-11-01','Approved'),(2,'2026-11-02','Draft'),
(3,'2026-11-03','Received'),(4,'2026-11-04','Approved'),
(5,'2026-11-05','Draft'),(6,'2026-11-06','Cancelled'),
(7,'2026-11-07','Approved'),(8,'2026-11-08','Received'),
(9,'2026-11-09','Draft'),(10,'2026-11-10','Approved');

INSERT dbo.PurchaseOrderLines(PurchaseOrderID,ProductID,OrderedQuantity,UnitCost) VALUES
(1,1,10,42000),(2,2,20,2500),(3,3,50,80),(4,4,8,6500),
(5,5,15,900),(6,6,25,350),(7,7,12,1800),(8,8,30,400),
(9,9,18,700),(10,10,6,3200);

INSERT dbo.SupplierFeed(SKU,SupplierCode,WarehouseCode,FeedQuantity,FeedReorderLevel) VALUES
('SKU1001','SUP001','WH01',20,6),
('SKU1002','SUP002','WH01',35,9),
('SKU1003','SUP003','WH02',110,25),
('SKU1004','SUP004','WH03',12,4),
('SKU1005','SUP005','WH04',28,7),
('SKU1006','SUP006','WH05',60,12),
('SKU1007','SUP007','WH06',18,5),
('SKU1008','SUP008','WH07',75,16),
('SKU1009','SUP009','WH08',45,10),
('SKU1010','SUP010','WH10',14,4);




-- SEQUENCE demonstration. PurchaseOrders already received 50001-50010.


SELECT NEXT VALUE FOR dbo.PurchaseOrderNumberSequence AS NextPONumber;
SELECT NEXT VALUE FOR dbo.PurchaseOrderNumberSequence AS NextPONumber;
SELECT PurchaseOrderID,PONumber,SupplierID,OrderDate,POStatus
FROM dbo.PurchaseOrders ORDER BY PurchaseOrderID;
GO

-- Four expected failures. TRY/CATCH reports the error and continues execution.
-- 1. Duplicate primary key.
BEGIN TRY
 SET IDENTITY_INSERT dbo.Categories ON;
 INSERT dbo.Categories(CategoryID,CategoryName) VALUES(1,N'Duplicate Category');
 SET IDENTITY_INSERT dbo.Categories OFF;
END TRY
BEGIN CATCH
 SET IDENTITY_INSERT dbo.Categories OFF;
 SELECT 'Duplicate primary key' AS TestCase,ERROR_NUMBER() AS ErrorNumber,ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO

-- 2. Foreign key failure: CategoryID 9999 does not exist.
BEGIN TRY
 INSERT dbo.Products(SKU,ProductName,CategoryID)
 VALUES('SKU-BAD-PARENT',N'Invalid Parent Product',9999);
END TRY
BEGIN CATCH
 SELECT 'Missing parent row' AS TestCase,ERROR_NUMBER() AS ErrorNumber,ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO

-- 3. CHECK failure: quantity cannot be negative. Product 2 / Warehouse 2 is a new pair.
BEGIN TRY
 INSERT dbo.Inventory(ProductID,SupplierID,WarehouseID,Quantity,ReorderLevel)
 VALUES(2,2,2,-5,5);
END TRY
BEGIN CATCH
 SELECT 'Negative quantity' AS TestCase,ERROR_NUMBER() AS ErrorNumber,ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO

-- 4. NOT NULL failure: ProductName is mandatory.
BEGIN TRY
 INSERT dbo.Products(SKU,ProductName,CategoryID)
 VALUES('SKU-NULL-NAME',NULL,1);
END TRY
BEGIN CATCH
 SELECT 'NULL in mandatory column' AS TestCase,ERROR_NUMBER() AS ErrorNumber,ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO


--5.Use MERGE with an OUTPUT clause to synchronise a supplier-feed table into the stock table and capture the inserted and updated rows. 


MERGE INTO Inventory AS Target
USING SupplierFeed AS Source
ON Target.ProductID = Source.FeedID

WHEN MATCHED THEN
    UPDATE SET Target.Quantity = Source.FeedQuantity

WHEN NOT MATCHED BY TARGET THEN
    INSERT (ProductID, Quantity)
    VALUES (Source.FeedID, Source.FeedQuantity)

OUTPUT
    $action AS ActionType,
    inserted.ProductID,
    deleted.Quantity AS OldQuantity,
    inserted.Quantity AS NewQuantity;



-- AND condition
select * from dbo.Inventory
where Quantity < 30 and ReorderLevel >=5 ;

-- OR condition
SELECT *
FROM dbo.Products
WHERE CategoryID = 1
   OR CategoryID = 2;

-- IN and WHERE
select * from dbo.Products where CategoryID in (1,2,8);

-- BETWEEN and AND
select * from dbo.Inventory where Quantity between 20 and 70;

-- Product names starting with S
SELECT *
FROM dbo.Products
WHERE ProductName LIKE 'S%';

-- Product names containing the word Book
SELECT *
FROM dbo.Products
WHERE ProductName LIKE '%Book%';

-- Product names ending with Set
SELECT *
FROM dbo.Products
WHERE ProductName LIKE '%Set';

-- Combine multiple conditions
SELECT
    p.SKU,
    p.ProductName,
    i.Quantity,
    i.ReorderLevel
FROM dbo.Products p
INNER JOIN dbo.Inventory i
    ON p.ProductID = i.ProductID
WHERE
    (i.Quantity < 30 OR i.Quantity BETWEEN 50 AND 70)
    AND i.ReorderLevel >= 5;

-- delete , drop , truncate
DELETE FROM dbo.Products
WHERE ProductID = 1;
SELECT * FROM dbo.Products;


TRUNCATE TABLE dbo.Products;

SELECT * FROM dbo.Products;

DROP TABLE dbo.Products;





