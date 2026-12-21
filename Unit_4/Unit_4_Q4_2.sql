-- Name: Ayush Singh
-- Roll Number: 10356
-- Unit Number: 4
-- Question Number: 4.2
-- Practical Title: Normalization Case Study: 1NF to BCNF

-- Assumption: one row per order/product, and Unit_Price is the catalog price
-- determined only by Product_ID (historical sale price would belong to Order_Item).
-- FD: Order_ID -> Order_Date, Customer_ID; Customer_ID -> Customer_Name, Customer_City;
--     Product_ID -> Product_Name, Unit_Price; (Order_ID,Product_ID) -> Quantity.
-- Candidate key: (Order_ID,Product_ID). Both must appear in every key.
-- Insertion anomaly: cannot store a new customer/product without placing an order.
-- Deletion anomaly: deleting the last item of an order can erase customer/product data.
-- Update anomaly: changing a customer's city requires updating multiple order rows.
-- 1NF: atomic values, no repeated groups, composite PK.
CREATE SCHEMA q42;
SET search_path TO q42;
CREATE TABLE orders_1nf(order_id INT,order_date DATE NOT NULL,customer_id INT NOT NULL,
 customer_name VARCHAR(60) NOT NULL,customer_city VARCHAR(60) NOT NULL,
 product_id INT,product_name VARCHAR(60) NOT NULL,unit_price NUMERIC(10,2) NOT NULL,
 quantity INT NOT NULL CHECK(quantity>0),PRIMARY KEY(order_id,product_id));
INSERT INTO orders_1nf VALUES
 (1,'2026-12-01',11,'Aman','Durg',101,'Keyboard',1000,1),
 (1,'2026-12-01',11,'Aman','Durg',102,'Mouse',400,2),
 (2,'2026-12-03',12,'Riya','Bhilai',102,'Mouse',400,1),
 (3,'2026-12-05',11,'Aman','Durg',101,'Keyboard',1000,1);
SELECT * FROM orders_1nf ORDER BY order_id,product_id;
-- 2NF: remove partial dependencies on Order_ID and Product_ID.
CREATE TABLE orders_2nf(order_id INT PRIMARY KEY,order_date DATE NOT NULL,
 customer_id INT NOT NULL,customer_name VARCHAR(60) NOT NULL,customer_city VARCHAR(60) NOT NULL);
CREATE TABLE product_2nf(product_id INT PRIMARY KEY,product_name VARCHAR(60) NOT NULL,
 unit_price NUMERIC(10,2) NOT NULL CHECK(unit_price>=0));
CREATE TABLE item_2nf(order_id INT REFERENCES orders_2nf,product_id INT REFERENCES product_2nf,
 quantity INT NOT NULL CHECK(quantity>0),PRIMARY KEY(order_id,product_id));
INSERT INTO orders_2nf SELECT DISTINCT order_id,order_date,customer_id,customer_name,customer_city FROM orders_1nf;
INSERT INTO product_2nf SELECT DISTINCT product_id,product_name,unit_price FROM orders_1nf;
INSERT INTO item_2nf SELECT order_id,product_id,quantity FROM orders_1nf;
SELECT * FROM orders_2nf ORDER BY order_id;
SELECT * FROM product_2nf ORDER BY product_id;
SELECT * FROM item_2nf ORDER BY order_id,product_id;
-- 3NF: remove transitive dependency Order_ID -> Customer_ID -> Customer details.
CREATE TABLE customer(customer_id INT PRIMARY KEY,customer_name VARCHAR(60) NOT NULL,
 customer_city VARCHAR(60) NOT NULL);
CREATE TABLE orders(order_id INT PRIMARY KEY,order_date DATE NOT NULL,
 customer_id INT NOT NULL REFERENCES customer);
CREATE TABLE product(product_id INT PRIMARY KEY,product_name VARCHAR(60) NOT NULL,
 unit_price NUMERIC(10,2) NOT NULL CHECK(unit_price>=0));
CREATE TABLE order_item(order_id INT REFERENCES orders,product_id INT REFERENCES product,
 quantity INT NOT NULL CHECK(quantity>0),PRIMARY KEY(order_id,product_id));
INSERT INTO customer SELECT DISTINCT customer_id,customer_name,customer_city FROM orders_2nf;
INSERT INTO orders SELECT order_id,order_date,customer_id FROM orders_2nf;
INSERT INTO product SELECT * FROM product_2nf;
INSERT INTO order_item SELECT * FROM item_2nf;
SELECT * FROM customer ORDER BY customer_id;
SELECT * FROM orders ORDER BY order_id;
SELECT * FROM product ORDER BY product_id;
SELECT * FROM order_item ORDER BY order_id,product_id;
-- BCNF check: every determinant is a candidate key of its relation:
-- Customer_ID, Order_ID, Product_ID, and (Order_ID,Product_ID), respectively.
-- Therefore all four relations are in BCNF; no further decomposition needed.
-- Lossless join: each decomposition uses a common attribute that is a key in
-- one component (Order_ID, Product_ID, Customer_ID), hence no spurious rows.
-- Verify reconstructed data equals original in BOTH directions.
CREATE VIEW reconstructed AS SELECT o.order_id,o.order_date,c.customer_id,c.customer_name,c.customer_city,
 p.product_id,p.product_name,p.unit_price,i.quantity
FROM orders o JOIN customer c USING(customer_id) JOIN order_item i USING(order_id)
JOIN product p USING(product_id);
SELECT * FROM reconstructed ORDER BY order_id,product_id;
SELECT (SELECT COUNT(*) FROM (SELECT * FROM orders_1nf EXCEPT SELECT * FROM reconstructed) a)
 + (SELECT COUNT(*) FROM (SELECT * FROM reconstructed EXCEPT SELECT * FROM orders_1nf) b)
 AS mismatched_rows;
-- Dependency preservation: all original FDs are enforceable by the PK of
-- exactly one of the four resulting relations without a join.
