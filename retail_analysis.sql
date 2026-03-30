-- 1.Data Understanding

--  Find total number of transactions.
SELECT count(sale_id) as total_transactions
from sales

--  Find total number of transactions.
SELECT count(sale_id) as total_transactions
from sales

--  Find total unique customers.
select count(distinct customer_id) as uni_customer
from customers

--  Find average order value.
select avg(amount) as average_order
from sales

--  Find total quantity sold.
select sum(quantity) as total_quantity
from sales

-- Find minimum and maximum sale amount.
select min(amount) as minimum_amount , max(amount) as maximum_amount
from sales

-- Find average discount given.
select avg(discount) as average_discount
from sales
  
-- Find total sales per store.
select store_id, sum(amount) as revenue
from Sales
group by store_id

-- Find total sales per category.
select product_id, sum(amount) as revenue
from Sales
group by product_id

-- Find number of transactions per day.
select sale_date,count(sale_id) as transactions
from sales
group by sale_date

-- 2.Data Cleaning

--  Replace NULL discount with 0.
SELECT discount,
NVL(discount, 0) AS discount_cleaned
FROM sales
  
-- Find number of NULL discounts.
SELECT COUNT(*) AS null_discounts
FROM sales
WHERE discount IS NULL

-- Calculate net revenue (amount - discount).
SELECT amount,discount,
amount - NVL(discount, 0) AS net_revenue
FROM sales

-- Replace NULL quantity with 1.
SELECT quantity,
NVL(quantity, 1) AS quantity_fixed
FROM sales

-- Identify rows where amount is NULL.
SELECT *FROM sales
WHERE amount IS NULL

-- Use COALESCE to handle multiple NULL columns.
SELECT COALESCE(discount, 0) AS discount_fixed
FROM sales

-- Create a cleaned column for revenue.
SELECT amount,discount,
(amount - COALESCE(discount, 0)) AS cleaned_revenue
FROM sales

-- Check percentage of missing data.
SELECT COUNT(CASE WHEN discount IS NULL THEN 1 END) * 100.0 / COUNT(*) 
AS pct_missing_discount
FROM sales

-- Flag rows with missing values.
SELECT s.*,
CASE 
    WHEN s.discount IS NULL OR s.amount IS NULL THEN 'Missing'
    ELSE 'Clean'
    END AS data_status
FROM sales s

-- Prepare dataset for analysis.
CREATE OR REPLACE VIEW sales_cleaned AS
SELECT 
    s.sale_id,
    s.customer_id,
    c.customer_name,
    s.store_id,
    st.store_name,
    s.product_id,
    p.category,
    s.sale_date,
    
    -- Cleaned fields
    NVL(s.amount, 0) AS amount,
    NVL(s.quantity, 1) AS quantity,
    NVL(s.discount, 0) AS discount,
    
    -- Derived column
    NVL(s.amount, 0) - NVL(s.discount, 0) AS net_revenue,
    
    -- Data quality flag
    CASE 
        WHEN s.amount IS NULL OR s.discount IS NULL THEN 'Missing'
        ELSE 'Clean'
    END AS data_status

FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
JOIN stores st ON s.store_id = st.store_id
JOIN products p ON s.product_id = p.product_id

-- 3.Data Filtering
  
--  Find sales in last 30 days.
SELECT * FROM sales_cleaned
WHERE sale_date >= (
    SELECT MAX(sale_date)
    FROM sales_cleaned
) - 30

-- Find sales above 5000.
select * from Sales
where amount>5000

-- Find sales between 1000 and 5000.
select * from sales
where amount between 1000 and 5000

-- Find sales from CMR store.
select * from sales
where store_id=1

-- Find Electronics category sales.
select * from sales
where product_id=1

-- Find sales excluding Grocery category.
select * from sales
where product_id!=3

-- Find customers from specific store.
select store_id,count(customer_id) as customer_count from sales
group by store_id

-- Find high discount transactions.
select * from sales
order by discount 
fetch first 10 rows only

-- Find low quantity sales.
select * from sales
order by quantity
fetch first 10 rows only

-- Find recent transactions.
SELECT * FROM sales
ORDER BY sale_date DESC
FETCH FIRST 10 ROWS ONLY

-- 4. Aggregation (GROUP BY)

--  Revenue per store.
SELECT STORE_ID,SUM(AMOUNT) AS revenue FROM SALES
group BY store_id

-- Revenue per category.
SELECT PRODUCT_ID,SUM(AMOUNT) AS revenue FROM SALES
group BY product_id

-- Revenue per customer.
SELECT CUSTOMER_ID,SUM(AMOUNT) AS revenue FROM SALES
group BY CUSTOMER_id
ORDER BY CUSTOMER_ID

-- Monthly revenue.
SELECT TO_CHAR(sale_date, 'YYYY-MM') AS month,
SUM(amount) AS monthly_revenue
FROM sales
GROUP BY TO_CHAR(sale_date, 'YYYY-MM')
ORDER BY month

-- Daily revenue.
SELECT TO_CHAR(sale_date, 'DD-MON-YYYY') AS day,
       SUM(amount) AS daily_revenue
FROM sales
GROUP BY TO_CHAR(sale_date, 'DD-MON-YYYY')
ORDER BY day

-- Average sales per store.
SELECT STORE_ID,ROUND(AVG(AMOUNT,2) AS AVG_REVENUE FROM Sales
GROUP BY STORE_ID

-- Total quantity per category.
SELECT PRODUCT_ID,SUM(quantity) FROM SALES
GROUP BY PRODUCT_ID

-- Total discount per store.
select store_id ,sum(discount) from sales
group by store_id

-- Customer-wise total spending.
select customer_id,sum(amount) from sales
group by customer_id
order by customer_id

-- Store-wise transaction count.
select store_id ,count(SALE_ID) as transactions from sales
group by store_id

-- 5.Having

  -- Customers with revenue > 20000.	
select customer_id,sum(amount) as revenue from sales
group by customer_id
having revenue>20000
order by customer_id

  -- Stores with revenue > 100000.
select store_id,sum(amount) as revenue from sales
group by store_id
having revenue>100000
order by store_id

  -- Categories with avg sales > 3000.
select PRODUCT_ID,avg(amount) as avg_revenue from sales
group by PRODUCT_ID
having avg_revenue>3000
order by PRODUCT_ID

  -- Customers with more than 5 transactions.
select customer_id,count(sale_id) as transactions from Sales
group by customer_id
having transactions > 5
order by customer_id

  -- Stores with high discount usage.
select store_id,sum(discount) as discounts from Sales
group by store_id
having discounts>10000

-- Categories with low performance.
select product_id,avg(amount) as revenue from sales
group by product_id
having revenue < 5000

-- Customers with high avg order value.
select customer_id,avg(amount) as revenue from sales
group by customer_id
having revenue>5000
order by customer_id

  -- Find top 5 customers using HAVING.
select customer_id,sum(amount) as revenue from sales
group by customer_id
having revenue>0
order by revenue desc
fetch first 5 rows only

-- Stores with max transactions.
select store_id,count(sale_id) as transactions from sales
group by store_id
having transactions>0
order by transactions DESC

