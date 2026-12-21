-- Name: Ayush Singh
-- Roll Number: 10356
-- Unit Number: 3
-- Question Number: 3.2
-- Practical Title: Retail Analytics Using Joins, Subqueries & Aggregates

CREATE SCHEMA q32;
SET search_path TO q32;
CREATE TABLE customer(customer_id INT PRIMARY KEY,name VARCHAR(70) NOT NULL);
CREATE TABLE product(product_id INT PRIMARY KEY,name VARCHAR(70) NOT NULL,category VARCHAR(50) NOT NULL);
CREATE TABLE orders(order_id INT PRIMARY KEY,customer_id INT NOT NULL REFERENCES customer,order_date DATE NOT NULL);
CREATE TABLE order_item(order_id INT REFERENCES orders,product_id INT REFERENCES product,
 quantity INT CHECK(quantity>0) NOT NULL,unit_price NUMERIC(10,2) CHECK(unit_price>=0) NOT NULL,
 PRIMARY KEY(order_id,product_id));
INSERT INTO customer VALUES (1,'Aman'),(2,'Riya'),(3,'Neha'),(4,'Kabir');
INSERT INTO product VALUES (11,'Keyboard','Electronics'),(12,'Mouse','Electronics'),
 (13,'Notebook','Stationery'),(14,'Pen','Stationery'),(15,'Headphones','Electronics');
INSERT INTO orders VALUES (101,1,'2026-10-05'),(102,2,'2026-10-08'),
 (103,1,'2026-11-12'),(104,3,'2026-11-18');
INSERT INTO order_item VALUES (101,11,1,1000),(101,12,2,400),
 (102,13,5,100),(103,14,10,20),(103,11,1,1000),(104,12,1,400);
-- 1. Customer-wise order totals, including customers with no orders.
SELECT c.customer_id,c.name,COUNT(DISTINCT o.order_id) AS orders_count,
 COALESCE(SUM(i.quantity*i.unit_price),0) AS total_spent
FROM customer c LEFT JOIN orders o USING(customer_id) LEFT JOIN order_item i USING(order_id)
GROUP BY c.customer_id,c.name ORDER BY c.customer_id;
-- 2. Never ordered products (correlated NOT EXISTS).
SELECT p.product_id,p.name FROM product p WHERE NOT EXISTS
 (SELECT 1 FROM order_item i WHERE i.product_id=p.product_id)
ORDER BY p.product_id;
-- 3. Highest-value order (non-correlated scalar subquery, handles ties).
WITH totals AS (SELECT order_id,SUM(quantity*unit_price) AS order_total FROM order_item GROUP BY order_id)
SELECT * FROM totals WHERE order_total=(SELECT MAX(order_total) FROM totals) ORDER BY order_id;
-- 4. Monthly revenue.
SELECT TO_CHAR(o.order_date,'YYYY-MM') AS month,SUM(i.quantity*i.unit_price) AS revenue
FROM orders o INNER JOIN order_item i USING(order_id)
GROUP BY TO_CHAR(o.order_date,'YYYY-MM') ORDER BY month;
-- 5. Category-wise sales.
SELECT p.category,SUM(i.quantity) AS units,SUM(i.quantity*i.unit_price) AS sales
FROM product p INNER JOIN order_item i USING(product_id)
GROUP BY p.category ORDER BY p.category;
-- Categories with revenue greater than 1000, demonstrating HAVING.
SELECT p.category,SUM(i.quantity*i.unit_price) AS sales
FROM product p JOIN order_item i USING(product_id) GROUP BY p.category
HAVING SUM(i.quantity*i.unit_price)>1000;
-- 6. Customers spending above average (all customers, including zero spend).
WITH spending AS (SELECT c.customer_id,c.name,COALESCE(SUM(i.quantity*i.unit_price),0) AS total_spent
 FROM customer c LEFT JOIN orders o USING(customer_id) LEFT JOIN order_item i USING(order_id)
 GROUP BY c.customer_id,c.name)
SELECT * FROM spending WHERE total_spent>(SELECT AVG(total_spent) FROM spending)
ORDER BY total_spent DESC;
