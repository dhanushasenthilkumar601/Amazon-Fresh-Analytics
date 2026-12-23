CREATE DATABASE amazon_fresh;
USE amazon_fresh;

CREATE TABLE Customers (
  CustomerID CHAR(36) PRIMARY KEY,
  Name VARCHAR(100) NOT NULL UNIQUE,
  Age INT NOT NULL CHECK (Age > 18),
  Gender VARCHAR(10),
  City VARCHAR(100),
  State VARCHAR(100),
  Country VARCHAR(50),
  SignupDate DATE,
  PrimeMember VARCHAR(3) DEFAULT 'No'
);

CREATE TABLE Suppliers (
  SupplierID CHAR(36) PRIMARY KEY,
  SupplierName VARCHAR(150),
  ContactPerson VARCHAR(100),
  Phone VARCHAR(30),
  City VARCHAR(100),
  State VARCHAR(100)
);

CREATE TABLE Products (
  ProductID CHAR(36) PRIMARY KEY,
  ProductName VARCHAR(100),
  Category VARCHAR(50),
  SubCategory VARCHAR(50),
  PricePerUnit DECIMAL(10,2),
  StockQuantity INT,
  SupplierID CHAR(36),
  FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID)
);

CREATE TABLE Orders (
  OrderID CHAR(36) PRIMARY KEY,
  CustomerID CHAR(36),
  OrderDate DATE,
  OrderAmount DECIMAL(10,2),
  DeliveryFee DECIMAL(10,2),
  DiscountApplied DECIMAL(10,2),
  FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE Order_Details (
  OrderDetailID INT AUTO_INCREMENT PRIMARY KEY,
  OrderID CHAR(36),
  ProductID CHAR(36),
  Quantity INT,
  UnitPrice DECIMAL(10,2),
  Discount DECIMAL(10,2),
  FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
  FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

CREATE TABLE Reviews (
  ReviewID CHAR(36) PRIMARY KEY,
  ProductID CHAR(36),
  CustomerID CHAR(36),
  Rating TINYINT CHECK (Rating BETWEEN 1 AND 5),
  ReviewText TEXT,
  FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
  FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- Fixes after import: 20 customers are exactly 18, 6 names repeat
ALTER TABLE Customers DROP CHECK customers_chk_1;
ALTER TABLE Customers ADD CONSTRAINT chk_age CHECK (Age >= 18);
ALTER TABLE Customers DROP INDEX Name;
-- Product SupplierIDs do not exist in Suppliers, so the key is removed
ALTER TABLE Products DROP FOREIGN KEY products_ibfk_1;


select count(*) from amazon_fresh.suppliers;
select count(*) from amazon_fresh.customers;


--  Customers from a specific city
select * from amazon_fresh.CUSTOMERS
WHERE City='Christopherland';
--  ALL PRODUCTS UNDER THE FRUITS CATEGORY
select * from amazon_fresh.Products
where Category='FRUITS';

-- Recreate Customers table with constraints
CREATE TABLE Customers_New (
  CustomerID CHAR(36) PRIMARY KEY,
  Name VARCHAR(100) UNIQUE,
  Age INT NOT NULL CHECK (Age > 18),
  Gender VARCHAR(10),
  City VARCHAR(100),
  State VARCHAR(100),
  Country VARCHAR(50),
  SignupDate DATE,
  PrimeMember VARCHAR(3) DEFAULT 'No'
);

-- Insert 3 new rows into Products
INSERT INTO amazon_fresh.Products
(ProductID, ProductName, Category, SubCategory, PricePerUnit, StockQuantity, SupplierID)
VALUES
(UUID(), 'Fresh Mango', 'Fruits', 'Sub-Fruits-1', 120.00, 250, '898ca408-050f-49be-b083-00eedf4bd064'),
(UUID(), 'Whole Wheat Bread', 'Bakery', 'Sub-Bakery-1', 45.00, 180, '898ca408-050f-49be-b083-00eedf4bd064'),
(UUID(), 'Toned Milk 1L', 'Dairy', 'Sub-Dairy-1', 60.00, 300, '898ca408-050f-49be-b083-00eedf4bd064');

SELECT * FROM amazon_fresh.Products
WHERE ProductName IN ('Fresh Mango', 'Whole Wheat Bread', 'Toned Milk 1L');

--  Stock before update
SELECT ProductID, ProductName, StockQuantity
FROM amazon_fresh.Products
WHERE ProductID = '69b8bd78-fc44-11f1-8ac7-0f887dd8c657';

--  Update stock quantity of one product
UPDATE amazon_fresh.Products
SET StockQuantity = 400
WHERE ProductID = '69b8bd78-fc44-11f1-8ac7-0f887dd8c657';

--  Stock after update
SELECT ProductID, ProductName, StockQuantity
FROM amazon_fresh.Products
WHERE ProductID = '69b8bd78-fc44-11f1-8ac7-0f887dd8c657';

--  Supplier before delete
SELECT * FROM amazon_fresh.Suppliers
WHERE City = 'Millerburgh';

-- Delete supplier by city
SET SQL_SAFE_UPDATES = 0;
DELETE FROM amazon_fresh.Suppliers
WHERE City = 'Millerburgh';
SET SQL_SAFE_UPDATES = 1;

-- Check it is gone (should return 0 rows)
SELECT * FROM amazon_fresh.Suppliers
WHERE City = 'Millerburgh';

-- Total suppliers now (should be 99)
SELECT COUNT(*) FROM amazon_fresh.Suppliers;



-- Task 6 (re-run): Update stock quantity
UPDATE amazon_fresh.Products
SET StockQuantity = 450
WHERE ProductID = '69b8bd78-fc44-11f1-8ac7-0f887dd8c657';


-- Ratings must be between 1 and 5
ALTER TABLE amazon_fresh.Reviews
ADD CONSTRAINT chk_rating CHECK (Rating BETWEEN 1 AND 5);

-- Default value for PrimeMember
ALTER TABLE amazon_fresh.Customers
ALTER COLUMN PrimeMember SET DEFAULT 'No';

--  Orders placed after 2024-01-01
SELECT * FROM amazon_fresh.Orders
WHERE OrderDate > '2024-01-01';

--  Products with average rating greater than 4
SELECT p.ProductID, p.ProductName,
       ROUND(AVG(r.Rating), 2) AS avg_rating
FROM amazon_fresh.Reviews r
JOIN amazon_fresh.Products p ON r.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName
HAVING AVG(r.Rating) > 4
ORDER BY avg_rating DESC;

-- Rank products by total sales
SELECT p.ProductName,
       SUM(od.Quantity * od.UnitPrice) AS total_sales
FROM amazon_fresh.Order_Details od
JOIN amazon_fresh.Products p ON od.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY total_sales DESC
LIMIT 10;

--  Total spending per customer
SELECT c.CustomerID, c.Name,
       SUM(o.OrderAmount) AS total_spent
FROM amazon_fresh.Customers c
JOIN amazon_fresh.Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.Name
ORDER BY total_spent DESC;

--  Rank customers by spending
SELECT c.Name,
       SUM(o.OrderAmount) AS total_spent,
       RANK() OVER (ORDER BY SUM(o.OrderAmount) DESC) AS spending_rank
FROM amazon_fresh.Customers c
JOIN amazon_fresh.Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.Name
ORDER BY spending_rank
LIMIT 10;

-- Customers who spent more than 5000
SELECT c.CustomerID, c.Name,
       SUM(o.OrderAmount) AS total_spent
FROM amazon_fresh.Customers c
JOIN amazon_fresh.Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.Name
HAVING SUM(o.OrderAmount) > 5000
ORDER BY total_spent DESC;

-- Task 11a: Total revenue per order (Orders JOIN Order_Details)
SELECT o.OrderID, o.OrderDate,
       SUM(od.Quantity * od.UnitPrice) AS order_revenue
FROM amazon_fresh.Orders o
JOIN amazon_fresh.Order_Details od ON o.OrderID = od.OrderID
GROUP BY o.OrderID, o.OrderDate
ORDER BY order_revenue DESC;

-- Task 11a: number of orders that have line items
SELECT COUNT(DISTINCT OrderID) AS orders_with_details
FROM amazon_fresh.Order_Details;

-- Task 11b: Customers with most orders in a period
SELECT c.CustomerID, c.Name, COUNT(o.OrderID) AS total_orders
FROM amazon_fresh.Customers c
JOIN amazon_fresh.Orders o ON c.CustomerID = o.CustomerID
WHERE o.OrderDate BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY c.CustomerID, c.Name
ORDER BY total_orders DESC
LIMIT 10;

-- Supplier with the most stock
SELECT SupplierID,
       COUNT(*) AS products_supplied,
       SUM(StockQuantity) AS total_stock
FROM amazon_fresh.Products
GROUP BY SupplierID
ORDER BY total_stock DESC
LIMIT 5;

-- Task 12a: Categories table
CREATE TABLE Categories (
  CategoryID INT AUTO_INCREMENT PRIMARY KEY,
  CategoryName VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO Categories (CategoryName)
SELECT DISTINCT Category FROM amazon_fresh.Products;

--  SubCategories table
CREATE TABLE SubCategories (
  SubCategoryID INT AUTO_INCREMENT PRIMARY KEY,
  SubCategoryName VARCHAR(50) NOT NULL UNIQUE,
  CategoryID INT NOT NULL,
  FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

INSERT INTO SubCategories (SubCategoryName, CategoryID)
SELECT DISTINCT p.SubCategory, c.CategoryID
FROM amazon_fresh.Products p
JOIN Categories c ON p.Category = c.CategoryName;

-- Task 12c: Products in 3NF
CREATE TABLE Products_3NF (
  ProductID CHAR(36) PRIMARY KEY,
  ProductName VARCHAR(100),
  SubCategoryID INT,
  PricePerUnit DECIMAL(10,2),
  StockQuantity INT,
  SupplierID CHAR(36),
  FOREIGN KEY (SubCategoryID) REFERENCES SubCategories(SubCategoryID)
);

INSERT INTO Products_3NF
SELECT p.ProductID, p.ProductName, sc.SubCategoryID,
       p.PricePerUnit, p.StockQuantity, p.SupplierID
FROM amazon_fresh.Products p
JOIN SubCategories sc ON p.SubCategory = sc.SubCategoryName;

SELECT 'Categories', COUNT(*) FROM Categories
UNION ALL SELECT 'SubCategories', COUNT(*) FROM SubCategories
UNION ALL SELECT 'Products_3NF', COUNT(*) FROM Products_3NF;

SELECT p.ProductName, sc.SubCategoryName, c.CategoryName
FROM Products_3NF p
JOIN SubCategories sc ON p.SubCategoryID = sc.SubCategoryID
JOIN Categories c ON sc.CategoryID = c.CategoryID
LIMIT 10;

--  Top 3 products by sales revenue (subquery)
SELECT ProductID, ProductName
FROM amazon_fresh.Products
WHERE ProductID IN (
    SELECT ProductID
    FROM (
        SELECT ProductID
        FROM amazon_fresh.Order_Details
        GROUP BY ProductID
        ORDER BY SUM(Quantity * UnitPrice) DESC
        LIMIT 3
    ) AS top3
);

-- with revenue
SELECT p.ProductName,
       (SELECT SUM(od.Quantity * od.UnitPrice)
        FROM amazon_fresh.Order_Details od
        WHERE od.ProductID = p.ProductID) AS total_revenue
FROM amazon_fresh.Products p
ORDER BY total_revenue DESC
LIMIT 3;

-- Customers with no orders (subquery)
SELECT CustomerID, Name, City
FROM amazon_fresh.Customers
WHERE CustomerID NOT IN (
    SELECT CustomerID FROM amazon_fresh.Orders
);

--  Cities with highest concentration of Prime members
SELECT City,
       COUNT(*) AS total_customers,
       SUM(PrimeMember = 'Yes') AS prime_members,
       ROUND(100 * SUM(PrimeMember = 'Yes') / COUNT(*), 1) AS prime_percent
FROM amazon_fresh.Customers
GROUP BY City
HAVING prime_members > 0
ORDER BY prime_members DESC, prime_percent DESC
LIMIT 10;

--  Prime members by state
SELECT State, COUNT(*) AS prime_members
FROM amazon_fresh.Customers
WHERE PrimeMember = 'Yes'
GROUP BY State
ORDER BY prime_members DESC
LIMIT 5;

--  Top 3 most frequently ordered categories
SELECT p.Category, COUNT(*) AS times_ordered
FROM amazon_fresh.Order_Details od
JOIN amazon_fresh.Products p ON od.ProductID = p.ProductID
GROUP BY p.Category
ORDER BY times_ordered DESC
LIMIT 3;

-- TCL 1: COMMIT
START TRANSACTION;

UPDATE amazon_fresh.Products
SET StockQuantity = StockQuantity - 10
WHERE ProductID = '69b8bd78-fc44-11f1-8ac7-0f887dd8c657';

SELECT ProductName, StockQuantity FROM amazon_fresh.Products
WHERE ProductID = '69b8bd78-fc44-11f1-8ac7-0f887dd8c657';

COMMIT;

-- TCL 2: ROLLBACK 
START TRANSACTION;

UPDATE amazon_fresh.Products
SET StockQuantity = 0
WHERE ProductID = '69b8bd78-fc44-11f1-8ac7-0f887dd8c657';

SELECT ProductName, StockQuantity FROM amazon_fresh.Products
WHERE ProductID = '69b8bd78-fc44-11f1-8ac7-0f887dd8c657';

ROLLBACK;

SELECT ProductName, StockQuantity FROM amazon_fresh.Products
WHERE ProductID = '69b8bd78-fc44-11f1-8ac7-0f887dd8c657';

-- TCL 3: SAVEPOINT (partial rollback)
START TRANSACTION;

UPDATE amazon_fresh.Products
SET StockQuantity = StockQuantity + 5
WHERE ProductID = '69b8bd78-fc44-11f1-8ac7-0f887dd8c657';

SAVEPOINT after_first_update;

UPDATE amazon_fresh.Products
SET StockQuantity =  StockQuantity + 100
WHERE ProductID = '69b8bd78-fc44-11f1-8ac7-0f887dd8c657';

ROLLBACK TO after_first_update;

COMMIT;

SELECT ProductName, StockQuantity FROM amazon_fresh.Products
WHERE ProductID = '69b8bd78-fc44-11f1-8ac7-0f887dd8c657';


