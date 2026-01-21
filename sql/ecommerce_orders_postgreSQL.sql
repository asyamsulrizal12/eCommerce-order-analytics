CREATE TABLE ecommerce_orders (
	OrderID VARCHAR(10) PRIMARY KEY,
	CustomerID VARCHAR(10),
	CustomerAge INT,
	CustomerGender VARCHAR(10),
	CustomerSegment VARCHAR(20),
	OrderDate DATE,
	DeliveryDate DATE,
	DeliveryTime INT,
	DeliveryStatus VARCHAR(20),
	DeliveryTimeSlot VARCHAR(20),
	DeliveryDistance NUMERIC(10,2),
	Province VARCHAR(100),
	WarehouseLocation VARCHAR(100),
	ProductID VARCHAR(10),
	ProductCategory VARCHAR(50),
	ProductPrice NUMERIC(12,0),
	Quantity INT,
	DiscountApplied NUMERIC(12,2),
	PaymentMethod VARCHAR(50),
	PaymentStatus VARCHAR(20),
	Currency VARCHAR(10),
	TaxAmount NUMERIC(10,2),
	ShippingFee NUMERIC(10,0),
	OrderValue NUMERIC(10,0)
);

-- Import CSV Data
-- COPY ecommerce_orders(OrderID, CustomerID, CustomerAge, CustomerGender, CustomerSegment, OrderDate, DeliveryDate, DeliveryTime, DeliveryStatus, DeliveryTimeSlot, DeliveryDistance, Province, WarehouseLocation, ProductID, ProductCategory, ProductPrice, Quantity, DiscountApplied, PaymentMethod, PaymentStatus, Currency, TaxAmount, ShippingFee, OrderValue)
-- FROM 'C:\Users\user\Downloads\Data analyst\eCommerce-order-analytics\data\cleaned\ecommerce_orders_cleaned.csv'
-- DELIMITER ','
-- CSV HEADER;
-- The import was failed when used this code, so i imported it from manually

-- Quick View
SELECT * FROM ecommerce_orders

-- Data Cleaning (Null Values)
SELECT COUNT(*) AS rows_with_null
FROM ecommerce_orders
WHERE row(OrderID, CustomerID, CustomerAge, CustomerGender, CustomerSegment, OrderDate, DeliveryDate, DeliveryTime, DeliveryStatus, DeliveryTimeSlot, DeliveryDistance, Province, WarehouseLocation, ProductID, ProductCategory, ProductPrice, Quantity, DiscountApplied, PaymentMethod, PaymentStatus, Currency, TaxAmount, ShippingFee, OrderValue) IS NULL;

DELETE FROM ecommerce_orders
WHERE OrderID IS NULL
	OR CustomerID IS NULL
   	OR CustomerAge IS NULL
  	OR CustomerGender IS NULL
   	OR CustomerSegment IS NULL
   	OR OrderDate IS NULL
  	OR DeliveryDate IS NULL
   	OR DeliveryTime IS NULL
   	OR DeliveryStatus IS NULL
   	OR DeliveryTimeSlot IS NULL
   	OR DeliveryDistance IS NULL
   	OR Province IS NULL
   	OR WarehouseLocation IS NULL
   	OR ProductID IS NULL
   	OR ProductCategory IS NULL
   	OR ProductPrice IS NULL
   	OR Quantity IS NULL
   	OR DiscountApplied IS NULL
   	OR PaymentMethod IS NULL
   	OR PaymentStatus IS NULL
   	OR Currency IS NULL
   	OR TaxAmount IS NULL
	OR ShippingFee IS NULL
	OR OrderValue IS NULL;

-- Data Cleaning (Duplicate Data from OrderID)
SELECT OrderID, COUNT(*) AS duplicate_count
FROM ecommerce_orders
GROUP BY OrderID
HAVING COUNT(*) > 1;

DELETE FROM ecommerce_orders a
USING ecommerce_orders b
WHERE a.ctid < b.ctid
AND a.OrderID = b.OrderID;

-- Data Cleaning (Check Orders with Negative Value)
SELECT *
FROM ecommerce_orders
WHERE ProductPrice < 0 OR DiscountApplied < 0 OR TaxAmount <0;

-- Data Cleaning (Payment Status Validation)
SELECT DISTINCT PaymentStatus FROM ecommerce_orders;

-- Analytical Queries (Top 10 Customers with a most order)
SELECT CustomerID, COUNT(*) AS total_orders, SUM(ProductPrice * Quantity) AS total_spent
FROM ecommerce_orders
GROUP BY CustomerID
ORDER BY total_orders DESC
LIMIT 10;

-- Average of Customer Age per Segment
SELECT CustomerSegment, ROUND(AVG(CustomerAge),2) AS avg_age
FROM ecommerce_orders
GROUP BY CustomerSegment;

-- Top 10 best-selling product
SELECT ProductID, ProductCategory, SUM(Quantity) AS total_quantity
FROM ecommerce_orders
GROUP BY ProductID, ProductCategory
ORDER BY total_quantity DESC
LIMIT 10;

-- Total Revenue per Product Category
SELECT ProductCategory, ROUND(SUM(ProductPrice*Quantity - DiscountApplied),0) AS total_revenue
FROM ecommerce_orders
GROUP BY ProductCategory
ORDER BY total_revenue DESC;

-- Delivery delay percentage
SELECT DeliveryStatus,
	ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM ecommerce_orders),2) AS percentage
FROM ecommerce_orders
GROUP BY DeliveryStatus;

-- Average delivery distance per province
SELECT Province, ROUND(AVG(DeliveryDistance),2) AS avg_distance
FROM ecommerce_orders
GROUP BY Province
ORDER BY avg_distance DESC;

-- Average lead time (days)
SELECT ROUND(AVG(DeliveryDate - OrderDate),2) AS avg_lead_time
FROM ecommerce_orders
WHERE DeliveryStatus != 'Cancelled';

-- Payment method distribution
SELECT PaymentMethod, COUNT(*) AS usage_count
FROM ecommerce_orders
GROUP BY PaymentMethod
ORDER BY usage_count DESC;

-- Cancellation rate per warehouse
SELECT WarehouseLocation,
	ROUND(SUM(CASE WHEN DeliveryStatus = 'Cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),2) AS cancellation_rate
FROM ecommerce_orders
GROUP BY WarehouseLocation
ORDER BY cancellation_rate DESC;

-- Monthly sales trends
SELECT TO_CHAR(OrderDate, 'YYYY-MM') AS month,
	ROUND(SUM(ProductPrice*Quantity - DiscountApplied),0) AS total_sales
FROM ecommerce_orders
GROUP BY month
ORDER BY month;

-- Order per time slot
SELECT DeliveryTimeSlot, COUNT(*) AS total_orders
FROM ecommerce_orders
GROUP BY DeliveryTimeSlot
ORDER BY total_orders DESC;

-- Calculate net revenue
SELECT ProductCategory,
	ROUND(SUM(ProductPrice * Quantity - DiscountApplied - TaxAmount),0) AS net_revenue
FROM ecommerce_orders
GROUP BY ProductCategory
ORDER BY net_revenue DESC;

-- Top 10 total spending per customer
SELECT CustomerID,
	ROUND(SUM(ProductPrice * Quantity - DiscountApplied),0) AS total_spent,
	COUNT(*) AS total_orders
FROM ecommerce_orders
GROUP BY CustomerID
ORDER BY total_spent DESC
LIMIT 10;

-- Percentage of failed transactions per payment method
SELECT PaymentMethod,
	ROUND(SUM(CASE WHEN PaymentStatus = 'Failed' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),2) AS failure_rate
FROM ecommerce_orders
GROUP BY PaymentMethod
ORDER BY failure_rate DESC;

-- Average lead time per warehouse
SELECT WarehouseLocation,
	ROUND(AVG(DeliveryDate - OrderDate),2) AS avg_lead_time
FROM ecommerce_orders
WHERE DeliveryStatus = 'On-time'
GROUP BY WarehouseLocation
ORDER BY avg_lead_time;

-- Average order value per segment
SELECT CustomerSegment,
	ROUND(AVG(ProductPrice * Quantity),2) AS avg_order_value,
	COUNT(*) AS total_orders
FROM ecommerce_orders
GROUP BY CustomerSegment
ORDER BY avg_order_value DESC;

-- Cohort Analysis (Customer by First Order Month)
SELECT DATE_TRUNC('month', first_order_date) AS cohort_month,
       COUNT(*) AS new_customers
FROM (
    SELECT CustomerID, MIN(OrderDate) AS first_order_date
    FROM ecommerce_orders
    GROUP BY CustomerID
) AS customer_cohort
GROUP BY cohort_month
ORDER BY cohort_month;

-- RFM (Recency, Frequency, Monetary) Segmentation
SELECT CustomerID,
	MAX(OrderDate) AS last_order_date,
	COUNT(*) AS frequency,
	ROUND(SUM(ProductPrice * Quantity - DiscountApplied),0) AS monetary
FROM ecommerce_orders
GROUP BY CustomerID;

-- Basket Analysis (Frequently Bought Products)
SELECT a.ProductCategory AS product_a,
	b.ProductCategory AS product_b,
    COUNT(*) AS pair_count
FROM ecommerce_orders a
JOIN ecommerce_orders b
	ON a.OrderID = b.OrderID AND a.ProductID <> b.ProductID
GROUP BY product_a, product_b
ORDER BY pair_count DESC
LIMIT 20;

-- Seasonality Check
SELECT EXTRACT(MONTH FROM OrderDate) AS month,
	ROUND(SUM(ProductPrice * Quantity - DiscountApplied),0) AS total_sales
FROM ecommerce_orders
GROUP BY month
ORDER BY month;

-- Customer Churn Indicator
SELECT CustomerID,
	MAX(OrderDate) AS last_order_date,
	CURRENT_DATE - MAX(OrderDate) AS days_since_last_order
FROM ecommerce_orders
GROUP BY CustomerID
ORDER BY days_since_last_order DESC;

-- 	Order Summary
CREATE VIEW order_summary AS
SELECT Province, PaymentMethod,
	COUNT(*) AS total_orders,
	AVG(ProductPrice*Quantity) AS avg_order_value
FROM ecommerce_orders
GROUP BY Province, PaymentMethod;

-- Revenue per Category
CREATE VIEW revenue_by_category AS
SELECT ProductCategory,
	SUM(ProductPrice*Quantity - DiscountApplied) AS total_revenue
FROM ecommerce_orders
GROUP BY ProductCategory;

-- Customer Segmentation
CREATE VIEW customer_segment_summary AS
SELECT CustomerSegment,
	COUNT(DISTINCT CustomerID) AS total_customers,
	AVG(CustomerAge) AS avg_age,
	SUM(ProductPrice*Quantity) AS total_spent
FROM ecommerce_orders
GROUP BY CustomerSegment;

-- Payment Performance
CREATE VIEW payment_performance AS
SELECT PaymentMethod,
	COUNT(*) AS total_transactions,
	SUM(CASE WHEN PaymentStatus = 'Paid' THEN 1 ELSE 0 END) AS successful,
	SUM(CASE WHEN PaymentStatus = 'Failed' THEN 1 ELSE 0 END) AS failed,
	SUM(CASE WHEN PaymentStatus = 'Pending' THEN 1 ELSE 0 END) AS pending
FROM ecommerce_orders
GROUP BY PaymentMethod;

-- Delivery Insights
CREATE VIEW delivery_insights AS
SELECT Province,
	COUNT(*) AS total_orders,
	SUM(CASE WHEN DeliveryStatus = 'On-time' THEN 1 ELSE 0 END) AS on_time,
	SUM(CASE WHEN DeliveryStatus = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled,
	AVG(DeliveryDate - OrderDate) AS avg_lead_time
FROM ecommerce_orders
GROUP BY Province;

-- RFM Segmentation
CREATE VIEW rfm_segmentation AS
SELECT CustomerID,
	MAX(OrderDate) AS last_order_date,
	COUNT(*) AS frequency,
	SUM(ProductPrice * Quantity - DiscountApplied) AS monetary
FROM ecommerce_orders
GROUP BY CustomerID;

-- Monthly Sales Trend
CREATE VIEW monthly_sales AS
SELECT TO_CHAR(OrderDate, 'YYYY-MM') AS month,
	SUM(ProductPrice * Quantity - DiscountApplied) AS total_sales
FROM ecommerce_orders
GROUP BY month
ORDER BY month;

-- Basket Pairs
CREATE VIEW basket_pairs AS
SELECT a.ProductCategory AS product_a,
	b.ProductCategory AS product_b,
	COUNT(*) AS pair_count
FROM ecommerce_orders a
JOIN ecommerce_orders b
	ON a.OrderID = b.OrderID AND a.ProductID <> b.ProductID
GROUP BY product_a, product_b;
