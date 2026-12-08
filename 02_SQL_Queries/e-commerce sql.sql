CREATE TABLE customers (
    customer_id VARCHAR(50),
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix VARCHAR(10),
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);

CREATE TABLE sellers (
    seller_id VARCHAR(50),
    seller_zip_code_prefix VARCHAR(10),
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);

CREATE TABLE products (
    product_id VARCHAR(50),
    product_category_name VARCHAR(100),
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);

CREATE TABLE category_translation (
    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100)
);

CREATE TABLE orders (
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);
CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price NUMERIC(10,2),
    freight_value NUMERIC(10,2)
);

CREATE TABLE order_payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(50),
    payment_installments INT,
    payment_value NUMERIC(10,2)
);

CREATE TABLE order_reviews (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title VARCHAR(500),
    review_comment_message VARCHAR(2000),
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

CREATE TABLE geolocation (
    geolocation_zip_code_prefix VARCHAR(10),
    geolocation_lat DOUBLE PRECISION,
    geolocation_lng DOUBLE PRECISION,
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(10)
);

select'orders'AS table_name,count(*)
AS total_rows
FROM orders

UNION ALL
select'customers',count(*) from customers


select'order_items',count(*) from order_items

select'order_payments',count(*) from order_payments

select'order_reviews',count(*) from order_reviews

select'category_translation',count(*) from category_translation

select'',count(*)

ALTER TABLE customers
ADD PRIMARY KEY (customer_id);

ALTER TABLE orders
ADD PRIMARY KEY (order_id);

ALTER TABLE products
ADD PRIMARY KEY (product_id);

ALTER TABLE sellers
ADD PRIMARY KEY (seller_id);

ALTER TABLE category_translation
ADD PRIMARY KEY (product_category_name);

ALTER TABLE order_items
ADD PRIMARY KEY (order_id, order_item_id);

ALTER TABLE orders
ADD FOREIGN KEY (customer_id)
REFERENCES customers(customer_id);

ALTER TABLE order_items
ADD FOREIGN KEY (order_id)
REFERENCES orders(order_id);

ALTER TABLE order_items
ADD FOREIGN KEY (product_id)
REFERENCES products(product_id);

ALTER TABLE order_items
ADD FOREIGN KEY (seller_id)
REFERENCES sellers(seller_id);

ALTER TABLE order_payments
ADD FOREIGN KEY (order_id)
REFERENCES orders(order_id);

ALTER TABLE order_reviews
ADD FOREIGN KEY (order_id)
REFERENCES orders(order_id);

-- 1. Total number of orders
SELECT COUNT(*) AS total_orders FROM orders;

-- 2. Customer records and unique customers
SELECT COUNT(*) AS customer_records,
 COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers;

-- 3. Orders by order_status
SELECT order_status, COUNT(*) AS orders
FROM orders GROUP BY order_status ORDER BY orders DESC;

-- 4. Total product sales value (price only, no freight)
SELECT SUM(price) AS total_product_sales FROM order_items;

-- 5. Total freight value
SELECT SUM(freight_value) AS total_freight FROM order_items;

-- 6. Top 10 categories by sales value (English names)
SELECT COALESCE(t.product_category_name_english, p.product_category_name) AS category,
 SUM(oi.price) AS sales_value
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN category_translation t ON p.product_category_name = t.product_category_name
GROUP BY 1 ORDER BY sales_value DESC LIMIT 10;

-- 7. Monthly order count
SELECT DATE_TRUNC('month', order_purchase_timestamp)::date AS month,
 COUNT(*) AS orders
FROM orders GROUP BY 1 ORDER BY 1;

-- 8. Most frequently used payment type
SELECT payment_type, COUNT(*) AS payment_rows
FROM order_payments GROUP BY payment_type ORDER BY payment_rows DESC LIMIT 1;

-- 9. Payment value by payment type
SELECT payment_type, SUM(payment_value) AS total_payment_value
FROM order_payments GROUP BY payment_type ORDER BY total_payment_value DESC;

-- 10. Average review score by product category
SELECT COALESCE(t.product_category_name_english, p.product_category_name) AS category,
 ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN category_translation t ON p.product_category_name = t.product_category_name
JOIN order_reviews r ON oi.order_id = r.order_id
GROUP BY 1 ORDER BY avg_review_score DESC;
Olist E-Commerce Dashboard | Easy Step-by-Step Guide Page 8

-- 11. Customers with more than one order (using customer_unique_id)
SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS orders
FROM customers c JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id
HAVING COUNT(DISTINCT o.order_id) > 1
ORDER BY orders DESC;

-- 12. Average delivery time in days (delivered orders only)
SELECT ROUND(AVG(EXTRACT(EPOCH FROM
 (order_delivered_customer_date - order_purchase_timestamp)) / 86400)::numeric, 2)
 AS avg_delivery_days
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;

-- 13. Orders delivered later than the estimated date
SELECT COUNT(*) AS late_orders
FROM orders
WHERE order_delivered_customer_date IS NOT NULL
 AND order_delivered_customer_date > order_estimated_delivery_date;
 
-- 14. Top 10 sellers by item sales value
SELECT seller_id, SUM(price) AS sales_value
FROM order_items GROUP BY seller_id ORDER BY sales_value DESC LIMIT 10;
