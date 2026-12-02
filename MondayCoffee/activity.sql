create schema mondaycoffee;
use mondaycoffee;
DESCRIBE customers;
DESCRIBE sales;

SELECT * FROM city LIMIT 10;

SELECT * FROM customers LIMIT 10;

SELECT * FROM products LIMIT 10;

SELECT * FROM sales LIMIT 10;

SELECT * FROM sales WHERE sale_id IS NULL OR sale_date IS NULL OR total_amount IS NULL;
SELECT * FROM customers WHERE customer_id IS NULL OR customer_name IS NULL;


SELECT customer_id, COUNT(*) 
FROM customers 
GROUP BY customer_id 
HAVING COUNT(*) > 1;

SELECT 
    s.sale_id, 
    s.total_amount, 
    (p.price * s.quantity) AS calculated_amount
FROM sales s
JOIN products p ON s.product_id = p.product_id
WHERE s.total_amount <> (p.price * s.quantity);

-- data transformation

CREATE VIEW vw_sales_report AS
SELECT 
    s.sale_id,
    STR_TO_DATE(s.sale_date, '%m/%d/%Y') AS formatted_sale_date,
    s.quantity,
    s.total_amount,
    s.rating,
    c.customer_id,
    c.customer_name,
    ci.city_name,
    ci.population,
    ci.estimated_rent,
    ci.city_rank,
    p.product_id,
    p.product_name,
    p.price
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
JOIN city ci ON c.city_id = ci.city_id
JOIN products p ON s.product_id = p.product_id;

-- total sales per city

SELECT ci.city_name, SUM(s.total_amount) AS total_sales
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
JOIN city ci ON c.city_id = ci.city_id
GROUP BY ci.city_name
ORDER BY total_sales DESC;

-- total transactions per city

SELECT ci.city_name, COUNT(s.sale_id) AS total_transactions
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
JOIN city ci ON c.city_id = ci.city_id
GROUP BY ci.city_name
ORDER BY total_transactions DESC;

-- unique customer per city

SELECT ci.city_name, COUNT(DISTINCT c.customer_id) AS unique_customers
FROM customers c
JOIN city ci ON c.city_id = ci.city_id
JOIN sales s ON c.customer_id = s.customer_id
GROUP BY ci.city_name
ORDER BY unique_customers DESC;

-- average order value per city

SELECT ci.city_name, AVG(s.total_amount) AS avg_order_value
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
JOIN city ci ON c.city_id = ci.city_id
GROUP BY ci.city_name
ORDER BY avg_order_value DESC;

-- product demand per city

SELECT ci.city_name, p.product_name, SUM(s.quantity) AS total_quantity_sold
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
JOIN city ci ON c.city_id = ci.city_id
JOIN products p ON s.product_id = p.product_id
GROUP BY ci.city_name, p.product_name
ORDER BY ci.city_name, total_quantity_sold DESC;

-- monthly sales trend

SELECT 
    DATE_FORMAT(STR_TO_DATE(sale_date, '%m/%d/%Y'), '%Y-%m') AS sales_month,
    SUM(total_amount) AS monthly_sales,
    COUNT(sale_id) AS monthly_transactions
FROM sales
GROUP BY sales_month
ORDER BY sales_month;

-- customer rating

SELECT ci.city_name, ROUND(AVG(s.rating), 2) AS avg_rating
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
JOIN city ci ON c.city_id = ci.city_id
GROUP BY ci.city_name
ORDER BY avg_rating DESC;

-- activity 5
--  top 3 places for expanstion

SELECT 
    ci.city_name,
    SUM(s.total_amount) AS total_sales,
    COUNT(s.sale_id) AS total_orders,
    COUNT(DISTINCT s.customer_id) AS unique_customers,
    ROUND(AVG(s.total_amount), 2) AS avg_order_value
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
JOIN city ci ON c.city_id = ci.city_id
GROUP BY ci.city_name
ORDER BY total_sales DESC, total_orders DESC
LIMIT 3;

