CREATE DATABASE `d2c-skincare-analytics`;
USE `d2c-skincare-analytics`;
SELECT 
    *
FROM
    `d2c-skincare-analytics`.products;
    
--  Initial data exploration to check imported product catalog --
SELECT 
    category, COUNT(product_id) AS total_products
FROM
    products
GROUP BY category;


SELECT DISTINCT
    category
FROM
    products ;
    
select*from products;

SELECT 
    *
FROM
    products
;
SELECT 
    *
FROM
    customers;
-- ================================================================================
--          SQL PROJECT ANSWERS: D2C SKINCARE & BUSINESS ANALYTICS
-- ================================================================================

-- --------------------------------------------------------------------------------
-- PART A: BEGINNER LEVEL (Data Retrieval & Filtering)
-- --------------------------------------------------------------------------------

-- QUESTION 1: Display all products that have  lowest stock at the top
SELECT 
    product_name, category, cost_price, stock_qty
FROM
    products
ORDER BY stock_qty ASC;
select*from products;


select*from orders;
SELECT 
    COUNT(*) AS total_orders
FROM
    orders
WHERE
    payment_method = "COD"  
;

select *from orders;
select rating, order_id,
case
 when rating>=4 then "excellent"
when rating>=3 then "good" 
when rating>=2 then "average"
else "rating no"
end AS rating_products
from reviews;
select*from orders ;
-- QUESTION 2: Display the  serums that have cost highest price desc
SELECT 
    product_name, cost_price 
FROM
    products
WHERE
    category = "serum" 
ORDER BY cost_price DESC;
select*from reviesws;
select*from products;
-- QUESTION 3: Extract new users who signed up within the last 30 days
SELECT customer_id, customer_name, signup_date
FROM customers 
WHERE signup_date >= CURRENT_DATE - INTERVAL 30 day;
select*from customers;
-- --list all customers from mumbai city
select *from customers 
where city="mumbai";
-- --display total orders placed and their revenue.
select*from orders;

SELECT 
    COUNT(order_id) AS total_orders,
    ROUND(SUM(final_amount), 2) AS total_revenue
FROM
    orders;
    select *from orders;
    select*from customers;
    
    SELECT 
    age_group, COUNT(*) AS total
FROM
    customers
GROUP BY age_group;
    
select*from customers;
select*from products;
select count(product_id) as product_count , category from products  group  by category order by product_count ;
select distinct category from products  ;
-- --find customers by gender
SELECT 
    COUNT(*) AS total_customers
FROM
    customers;
    select *from products;


-- QUESTION 4: Identify all skincare products completely out of stock
SELECT product_name, stock_qty, category 
FROM products 
WHERE stock_qty = 10;

-- QUESTION 5: List unique categories and the count of distinct products in each
SELECT category, COUNT(product_id) AS total_products 
FROM products 
GROUP BY category;
select avg(rating) from reviews;
select *from reviews;
select*from products;






SELECT 
    r.rating, r.review_id, p.product_name, p.category
FROM
    reviews r
        JOIN
    products p ON r.product_id = p.product_id
WHERE
    rating >= (SELECT 
            AVG(rating)
        FROM
            reviews)
	
  order by r.rating desc ;

 
 
 select*from products;
-- --------------------------------------------------------------------------------
-- PART B: INTERMEDIATE LEVEL (Joins, Aggregations & Grouping)
-- --------------------------------------------------------------------------------
select*from customers;
-- QUESTION 6: Geographical sales breakdown (Total Orders and Revenue by State)
SELECT 
    c.state,
    COUNT(o.order_id) AS total_orders,
    ROUND(SUM(o.final_amount), 2) AS total_revenue
FROM
    customers c
        JOIN
    orders o ON c.customer_id = o.customer_id
WHERE
    o.order_status = 'Delivered'
GROUP BY c.state
ORDER BY total_revenue DESC;


select*from customers;
select*from orders;


SELECT 
    COUNT(customer_id) AS Total_Female
FROM
    customers
WHERE
    Gender = 'Female'
GROUP BY age_group;
-- QUESTION 7: Top 3 best-selling products by volume (quantity sold)
SELECT 
    p.product_name, SUM(oi.quantity) AS total_units_sold
FROM
    order_items oi
        JOIN
    products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_units_sold DESC
LIMIT 3;
select*from customers;
-- QUESTION 8: Calculate Average Order Value (AOV) per customer
SELECT 
    c.customer_id,
    c.customer_name,
    AVG(o.final_amount) AS avg_order_value
FROM
    customers c
        JOIN
    orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id , c.customer_name
ORDER BY avg_order_value DESC;

SELECT 
    *
FROM
    orders;

-- QUESTION 9: Cart Abandonment Analysis (Inactive users with 0 purchases)
SELECT 
    c.customer_id, c.customer_name
FROM
    customers c
        LEFT JOIN
    orders o ON c.customer_id = o.customer_id
WHERE
    o.order_id IS NULL;

-- QUESTION 10: Total revenue generated during July 2026
SELECT SUM(final_amount) AS july_revenue 
FROM orders 
WHERE order_date >= '2024-01-01' AND order_date < '2024-03-01'
  AND order_status = 'Delivered';
  select*from orders;


-- --------------------------------------------------------------------------------
-- PART C: ADVANCED LEVEL (Window Functions, CTEs & Analytics)
-- --------------------------------------------------------------------------------

-- QUESTION 11: Categorize users into Repeat Customers vs One-Time Buyers
SELECT customer_id, COUNT(order_id) AS order_count,
       CASE WHEN COUNT(order_id) > 1 THEN 'Repeat Customer' 
            ELSE 'One-Time Buyer' 
       END AS customer_type
FROM orders
GROUP BY customer_id ;

-- QUESTION 12: Month-over-Month (MoM) Revenue Growth Rate using LAG()
WITH MonthlyRevenue AS (
    SELECT DATE_TRUNC('month', order_date) AS order_month,
           SUM(total_amount) AS current_month_revenue
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT order_month, current_month_revenue,
       LAG(current_month_revenue) OVER (ORDER BY order_month) AS previous_month_revenue,
       ((current_month_revenue - LAG(current_month_revenue) OVER (ORDER BY order_month)) / 
        LAG(current_month_revenue) OVER (ORDER BY order_month)) * 100 AS growth_percentage
FROM MonthlyRevenue;

-- QUESTION 13: RFM Recency calculation (Days since most recent order)
SELECT user_id, 
       CURRENT_DATE - MAX(order_date) AS recency_days
FROM orders 
GROUP BY user_id;

-- QUESTION 14: Loyalty Tiering using NTILE(5) based on lifetime spend
SELECT customer_id, 
       SUM(final_amount) AS lifetime_spend,
       NTILE(5) OVER (ORDER BY SUM(final_amount) ASC) AS loyalty_tier
FROM orders
GROUP BY customer_id ;

-- QUESTION 15: Rank products within each category by revenue generated
WITH productrevenue AS (
   SELECT 
    p.category,
    p.product_name,
    SUM(oi.unit_price*oi.quantity) AS total_revenue
FROM
    order_items oi
        JOIN
    products p ON oi.product_id = p.product_id
GROUP BY p.category , p.product_name
)
SELECT category, product_name, total_revenue,
       DENSE_RANK() OVER (PARTITION BY category ORDER BY total_revenue DESC) AS category_rank
	FROM ProductRevenue;
select*from order_items;