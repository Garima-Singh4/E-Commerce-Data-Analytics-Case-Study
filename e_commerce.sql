-- =========================================================
-- 📊 E-COMMERCE CASE STUDY: DATA CLEANING & VALIDATION
-- =========================================================

-- 🔹 Step 1: Database Setup
CREATE DATABASE IF NOT EXISTS e_commerce;
USE e_commerce;

-- =========================================================
-- 🔹 Step 2: Initial Data Exploration
-- =========================================================

SELECT * FROM customers_ecommerce;
SELECT * FROM products_ecommerce;
SELECT * FROM orders_ecommerce;
SELECT * FROM orderdetails_ecommerce;

-- Table Structure
DESC customers_ecommerce;
DESC products_ecommerce;
DESC orders_ecommerce;
DESC orderdetails_ecommerce;

-- =========================================================
-- 🔹 Step 3: Missing Value Analysis
-- =========================================================

SELECT * FROM customers_ecommerce
WHERE customer_id IS NULL OR customer_name IS NULL;

SELECT * FROM products_ecommerce
WHERE price IS NULL;

SELECT * FROM orders_ecommerce
WHERE order_date IS NULL;

SELECT * FROM orderdetails_ecommerce
WHERE quantity IS NULL;

-- =========================================================
-- 🔹 Step 4: Duplicate Record Check
-- =========================================================

SELECT customer_id, COUNT(*) 
FROM customers_ecommerce
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT product_id, COUNT(*) 
FROM products_ecommerce
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT order_id, COUNT(*) 
FROM orders_ecommerce
GROUP BY order_id
HAVING COUNT(*) > 1;

-- =========================================================
-- 🔹 Step 5: Referential Integrity Validation
-- =========================================================

-- Orders → Customers
SELECT o.*
FROM orders_ecommerce o
LEFT JOIN customers_ecommerce c
ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- OrderDetails → Products
SELECT od.*
FROM orderdetails_ecommerce od
LEFT JOIN products_ecommerce p
ON od.product_id = p.product_id
WHERE p.product_id IS NULL;

-- OrderDetails → Orders
SELECT od.*
FROM orderdetails_ecommerce od
LEFT JOIN orders_ecommerce o
ON od.order_id = o.order_id
WHERE o.order_id IS NULL;

-- =========================================================
-- 🔹 Step 6: Business Logic Validation
-- =========================================================

-- Validate Order Totals
SELECT o.order_id,
       MAX(o.total_amount) AS total_amount,
       SUM(od.quantity * od.price_per_unit) AS calculated_total
FROM orders_ecommerce o
JOIN orderdetails_ecommerce od
ON o.order_id = od.order_id
GROUP BY o.order_id
HAVING total_amount != calculated_total;

-- Invalid Values Check
SELECT * FROM products_ecommerce WHERE price <= 0;
SELECT * FROM orderdetails_ecommerce WHERE quantity <= 0;
SELECT * FROM orderdetails_ecommerce WHERE price_per_unit <= 0;
SELECT * FROM orders_ecommerce WHERE total_amount <= 0;

-- =========================================================
-- 🔹 Step 7: Data Standardization Check
-- =========================================================

SELECT DISTINCT category FROM products_ecommerce;
SELECT DISTINCT location FROM customers_ecommerce;

-- Optional Standardization
-- UPDATE customers_ecommerce SET location = LOWER(TRIM(location));
-- UPDATE products_ecommerce SET category = LOWER(TRIM(category));

-- =========================================================
-- ✅ DATA CLEANING COMPLETED
-- =========================================================



-- =========================================================
-- 📈 E-COMMERCE DATA ANALYSIS & INSIGHTS
-- =========================================================

-- =========================================================
-- 🔹 Step 8: Product Performance Analysis
-- =========================================================

-- Top 5 Products by Revenue
SELECT p.product_id,
       p.product_name,
       SUM(od.quantity * od.price_per_unit) AS total_revenue
FROM orderdetails_ecommerce od
JOIN products_ecommerce p ON od.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC
LIMIT 5;

-- Top Products by Quantity
SELECT p.product_id,
       p.product_name,
       SUM(od.quantity) AS total_quantity
FROM orderdetails_ecommerce od
JOIN products_ecommerce p ON od.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_quantity DESC
LIMIT 5;

-- =========================================================
-- 🔹 Step 9: Sales Trend Analysis
-- =========================================================

-- Monthly Revenue
SELECT DATE_FORMAT(order_date, '%Y-%m') AS month,
       SUM(total_amount) AS monthly_revenue,
       COUNT(order_id) AS total_orders
FROM orders_ecommerce
GROUP BY month
ORDER BY month;

-- Month-on-Month Growth %
SELECT month,
       revenue,
       ROUND(
           (revenue - LAG(revenue) OVER (ORDER BY month)) /
           LAG(revenue) OVER (ORDER BY month) * 100, 2
       ) AS percent_change
FROM (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS month,
           SUM(total_amount) AS revenue
    FROM orders_ecommerce
    GROUP BY month
) t;

-- =========================================================
-- 🔹 Step 10: Category Analysis
-- =========================================================

SELECT p.category,
       SUM(od.quantity * od.price_per_unit) AS total_revenue
FROM orderdetails_ecommerce od
JOIN products_ecommerce p ON od.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;

-- =========================================================
-- 🔹 Step 11: Customer Analysis
-- =========================================================

-- Top Customers
SELECT c.customer_id,
       c.customer_name,
       SUM(o.total_amount) AS total_spent
FROM customers_ecommerce c
JOIN orders_ecommerce o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC
LIMIT 5;

-- Customer Segmentation
SELECT c.customer_id,
       SUM(o.total_amount) AS total_spent,
       CASE 
           WHEN SUM(o.total_amount) > 5000 THEN 'High Value'
           WHEN SUM(o.total_amount) BETWEEN 2000 AND 5000 THEN 'Medium Value'
           ELSE 'Low Value'
       END AS customer_segment
FROM customers_ecommerce c
JOIN orders_ecommerce o ON c.customer_id = o.customer_id
GROUP BY c.customer_id;

-- =========================================================
-- 🔹 Step 12: Location Analysis
-- =========================================================

SELECT location,
       COUNT(customer_id) AS total_customers
FROM customers_ecommerce
GROUP BY location
ORDER BY total_customers DESC
LIMIT 3;

-- =========================================================
-- 🔹 Step 13: Customer Engagement Analysis
-- =========================================================

SELECT order_count AS NumberOfOrders,
       COUNT(customer_id) AS CustomerCount
FROM (
    SELECT customer_id,
           COUNT(order_id) AS order_count
    FROM orders_ecommerce
    GROUP BY customer_id
) t
GROUP BY order_count
ORDER BY NumberOfOrders;

-- =========================================================
-- 🔹 Step 14: Product Deep Dive
-- =========================================================

-- High Value Products (Avg Qty = 2)
SELECT product_id,
       AVG(quantity) AS avg_quantity,
       SUM(quantity * price_per_unit) AS total_revenue
FROM orderdetails_ecommerce
GROUP BY product_id
HAVING AVG(quantity) = 2
ORDER BY total_revenue DESC;

-- Fast Turnover Products
SELECT product_id,
       COUNT(*) AS sales_frequency
FROM orderdetails_ecommerce
GROUP BY product_id
ORDER BY sales_frequency DESC
LIMIT 5;

-- =========================================================
-- 🔹 Step 15: Growth & Trend Analysis
-- =========================================================

-- Avg Order Value Trend
SELECT month,
       ROUND(avg_order_value, 2) AS AvgOrderValue,
       ROUND(avg_order_value - LAG(avg_order_value) OVER (ORDER BY month), 2) AS ChangeInValue
FROM (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS month,
           AVG(total_amount) AS avg_order_value
    FROM orders_ecommerce
    GROUP BY month
) t;

-- =========================================================
-- 🔹 Step 16: Customer Growth Analysis
-- =========================================================

SELECT DATE_FORMAT(first_order_date, '%Y-%m') AS month,
       COUNT(customer_id) AS new_customers
FROM (
    SELECT customer_id,
           MIN(order_date) AS first_order_date
    FROM orders_ecommerce
    GROUP BY customer_id
) t
GROUP BY month
ORDER BY month;

-- =========================================================
-- ✅ DATA ANALYSIS COMPLETED
-- =========================================================

/*
📌 FINAL INSIGHTS:

✔ Top products drive most revenue
✔ Sales show seasonal fluctuations
✔ High-value customers are key
✔ Customer engagement is low (many one-time buyers)

📦 RECOMMENDATIONS:
- Focus on top-performing products
- Improve customer retention strategies
- Optimize marketing during peak months
- Improve low-performing products
*/