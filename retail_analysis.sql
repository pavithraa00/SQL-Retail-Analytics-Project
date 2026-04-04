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

--6. CASE WHEN

-- Classify customers as High/Medium/Low spenders.
SELECT 
    customer_id,avg(amount) AS total_spent,
    CASE 
        WHEN avg(amount) >= 5000 THEN 'High Spender'
        WHEN avg(amount) >= 3000 THEN 'Medium Spender'
        ELSE 'Low Spender'
        END AS spender_category
FROM sales
GROUP BY customer_id
            
-- Classify transactions as Big/Small.
select sale_id,amount,
case 
    when amount>=10000 then 'BIG'
    else 'SMALL'
    end as transacation_type
from sales

-- Create discount flag.
select sale_id,discount,
case 
    when discount>=150 then 1
    else 0
    end as discount_flag
from sales
order by sale_id

-- Segment stores based on revenue.
select store_id,round(avg(amount),2) as revenue,
CASE
    when avg(amount) > 5000 then 'HIGH'
    when avg(amount) > 4000 then 'MODERATE'
    else 'LOW'
    end as segmentation
from sales
group by store_id

-- Categorize customers based on frequency.
select customer_id,count(sale_id) as transactions,
case
    when count(sale_id) >=20 then 'FREGUENT'
    else 'NOT FREQUENT'
    end as customer_category
from sales
group by customer_id
order by customer_id

-- Create sales buckets.
SELECT sale_id,amount,
CASE 
    WHEN amount < 1000 THEN '0-999'
    WHEN amount < 5000 THEN '1000-4999'
    WHEN amount < 10000 THEN '5000-9999'
    ELSE '10000+'
    END AS sales_bucket
FROM sales

-- Identify premium customers.
select customer_id,round(avg(amount),2) as revenue,
CASE
    when avg(amount) > 5000 then 'PREMIUM CUSTOMER'
    else 'REGULAR CUSTOMER'
    end as customer_type
from sales
group by customer_id
order by customer_id

-- Mark high-value transactions.
select sale_id,sum(Amount) as revenue,
case
    when sum(amount)>5000 then 'HIGH VALUE'
    else 'LOW VALUE'
    end as transacation_type
from sales
group by sale_id

-- Classify categories based on performance.
select product_id,round(avg(amount),2) as revenue,
CASE
    when avg(amount) > 5000 then 'HIGH'
    when avg(amount) > 4000 then 'MODERATE'
    else 'LOW'
    end as performance
from sales
group by product_id

-- Create custom labels for reporting.
SELECT 
    customer_id,
    SUM(amount) AS total_spent,
    CASE 
        WHEN SUM(amount) >= 100000 THEN 'VIP Customer'
        WHEN SUM(amount) >= 80000 THEN 'Premium Customer'
        WHEN sum(amount)>75000 THEN 'Frequent Buyer'
        ELSE 'Regular Customer'
    END AS customer_label
FROM sales
GROUP BY customer_id

-- 7.Joins

-- Join sales with customers table.
select s.sale_id,s.amount,c.customer_id,c.customer_name
from sales s
join customers c
on s.customer_id=c.customer_id
order by customer_id

-- Join sales with stores table.
select s.sale_id,s.amount,st.store_id,store_name
from sales s
join stores st
on s.store_id=st.store_id

-- Join sales with products table.
select s.sale_id,s.amount,p.product_id,p.category
from sales s
join products p
on s.product_id=p.product_id

-- Find customer name with store name and sales.
select c.customer_name,st.store_name,s.amount
from sales s
join customers c 
on s.customer_id=c.customer_id
join stores st
on s.store_id=st.store_id

-- Find category-wise revenue using joins.
select p.product_id,p.category,sum(s.amount) as revenue
from sales s
join products p
on s.product_id=p.product_id
group by p.product_id,p.category

-- Find store-wise customer count.
SELECT st.store_id,st.store_name,
COUNT(DISTINCT s.customer_id) AS customer_count
FROM stores st	
LEFT JOIN sales s 
oN st.store_id = s.store_id
GROUP BY st.store_id, st.store_name            
                     
-- Find top product per store.
SELECT s.store_id,st.store_name,p.category,SUM(s.amount) AS total_sales
FROM sales s
JOIN products p 
    ON s.product_id = p.product_id
JOIN stores st 
    ON s.store_id = st.store_id
GROUP BY s.store_id, st.store_name, p.category
HAVING SUM(s.amount) = (
    SELECT MAX(sub.total_sales)
    FROM (
        SELECT store_id,product_id,SUM(amount) AS total_sales
        FROM sales
        GROUP BY store_id, product_id
    ) sub
    WHERE sub.store_id = s.store_id
)
order by total_sales desc

-- Find customers who purchased from multiple stores.
select s.customer_id,count(distinct s.store_id) as transactions
from sales s
group by s.customer_id
having count(distinct s.store_id)>1
order by customer_id

-- Find sales with product category.
SELECT s.sale_id,s.amount,p.category
FROM sales s
JOIN products p 
ON s.product_id = p.product_id

-- Find revenue per customer per store.
SELECT s.customer_id,s.store_id,SUM(s.amount) AS revenue
FROM sales s
GROUP BY s.customer_id, s.store_id
order by s.customer_id
           
-- Find customers with no transactions (LEFT JOIN).
SELECT c.customer_id,c.customer_name
FROM customers c
LEFT JOIN sales s 
ON c.customer_id = s.customer_id
WHERE s.customer_id IS NULL

-- Find missing product mappings.
SELECT p.product_id,p.category
FROM products p
LEFT JOIN sales s 
ON p.product_id = s.product_id
WHERE s.product_id IS NULL

-- Find store performance using joins.
SELECT st.store_id,st.store_name,SUM(s.amount) AS total_sales
FROM stores st
LEFT JOIN sales s 
ON st.store_id = s.store_id
GROUP BY st.store_id, st.store_name

-- Find cross-category purchases.
SELECT s.customer_id,COUNT(DISTINCT p.CATEGORY) AS category_count
FROM sales s
JOIN products p 
ON s.product_id = p.product_id
GROUP BY s.customer_id
HAVING COUNT(DISTINCT p.category) > 1
order by s.customer_id

-- Find total revenue using joins.
SELECT SUM(s.amount) AS total_revenue
FROM sales s

-- 8.Window Functions

-- Calculate total spend per customer using window function.
SELECT sale_id,customer_id,net_revenue,
SUM(net_revenue) OVER (PARTITION BY customer_id) AS total_spend
FROM sales_cleaned

-- Rank customers by revenue.
SELECT customer_id,total_revenue,
RANK() OVER (
    ORDER BY total_revenue DESC
) AS rnk
FROM (
SELECT customer_id, SUM(net_revenue) AS total_revenue
FROM sales_cleaned
GROUP BY customer_id
)

-- Find top customer per store.
SELECT *
FROM (
    SELECT store_name,customer_id,SUM(net_revenue) AS total_spent,
    RANK() OVER (
        PARTITION BY store_name 
        ORDER BY SUM(net_revenue) DESC
    ) AS rnk
    FROM sales_cleaned
    GROUP BY store_name, customer_id
)
WHERE rnk = 1

-- Calculate running total of sales.
SELECT sale_date,net_revenue,SUM(net_revenue) OVER (
        ORDER BY sale_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM sales_cleaned

-- Find previous sale using LAG.
SELECT sale_id,sale_date,net_revenue,
LAG(net_revenue) OVER (
    ORDER BY sale_date
) AS prev_sale
FROM sales_cleaned

-- Find next sale using LEAD.
SELECT sale_id,sale_date,net_revenue,
LEAD(net_revenue) OVER (ORDER BY sale_date) AS next_sale
FROM sales_cleaned
                        
-- Calculate sales growth.
SELECT sale_id,sale_date,net_revenue,
net_revenue - NVL(LAG(net_revenue) OVER (ORDER BY sale_date),0) AS growth
FROM sales_cleaned

-- Find difference between transactions.
SELECT sale_id,net_revenue,
net_revenue - LAG(net_revenue) OVER (ORDER BY sale_id) AS diff
FROM sales_cleaned

-- Calculate cumulative revenue.
SELECT sale_id,net_revenue,SUM(net_revenue) OVER (
    ORDER BY sale_id
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
) AS cumulative_revenue
FROM sales_cleaned

-- Find moving average of sales.
SELECT sale_id,net_revenue,AVG(net_revenue) OVER (
    ORDER BY sale_id 
    ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
) AS moving_avg
FROM sales_cleaned

-- Rank stores by revenue.
SELECT store_name,total_revenue,RANK() OVER (
    ORDER BY total_revenue DESC
) AS rnk
FROM (
    SELECT store_name, SUM(net_revenue) AS total_revenue
    FROM sales_cleaned
    GROUP BY store_name
)

-- Find second highest sale.
SELECT * FROM (
    SELECT sale_id,net_revenue,DENSE_RANK() OVER (
        ORDER BY net_revenue DESC
        ) AS rnk
    FROM sales_cleaned
)
WHERE rnk = 2                     

-- Partition data by store and analyze.
SELECT store_name,sale_id,net_revenue,SUM(net_revenue) OVER (
    PARTITION BY store_name
) AS store_total
FROM sales_cleaned

-- Find customer ranking per store.
SELECT store_name,customer_id,total_spent,RANK() OVER (
    PARTITION BY store_name 
    ORDER BY total_spent DESC
) AS rnk
FROM (
    SELECT store_name,customer_id,SUM(net_revenue) AS total_spent
    FROM sales_cleaned
    GROUP BY store_name, customer_id
)

-- Calculate frequency using window.
SELECT customer_id,COUNT(*) OVER (
    PARTITION BY customer_id
) AS transaction_count
FROM sales_cleaned

-- 9.NTILE / Segmentation

-- Divide customers into 4 segments.
SELECT customer_id,total_spent,
NTILE(4) OVER (ORDER BY total_spent DESC) AS segment
FROM (
    SELECT customer_id,SUM(amount) AS total_spent
    FROM sales
    GROUP BY customer_id
) t

-- Identify top 25% customers.
SELECT * FROM (
    SELECT customer_id,SUM(amount) AS total_spent,
    NTILE(4) OVER (ORDER BY SUM(amount) DESC) AS quartile
    FROM sales
    GROUP BY customer_id
) t
WHERE quartile = 1

-- Identify bottom 25% customers.
SELECT * FROM (
    SELECT customer_id,SUM(amount) AS total_spent,
    NTILE(4) OVER (ORDER BY SUM(amount) DESC) AS quartile
    FROM sales
    GROUP BY customer_id
) t
WHERE quartile = 4

-- Segment stores into 3 groups.
SELECT store_id,total_sales,
NTILE(3) OVER (ORDER BY total_sales DESC) AS store_segment
FROM (
    SELECT store_id,SUM(amount) AS total_sales
    FROM sales
    GROUP BY store_id
) t
 
-- Create quartiles based on revenue.
SELECT customer_id,total_spent,
NTILE(4) OVER (ORDER BY total_spent DESC) AS quartile
FROM (
    SELECT customer_id, SUM(amount) AS total_spent
    FROM sales
    GROUP BY customer_id
) t

-- Segment customers per store.
SELECT customer_id,store_id,total_spent,
NTILE(3) OVER (PARTITION BY store_id ORDER BY total_spent DESC) AS segment
FROM (
    SELECT customer_id,store_id,SUM(amount) AS total_spent
    FROM sales
    GROUP BY customer_id, store_id
) t

-- Identify premium segment.
SELECT customer_id,SUM(amount) AS total_spent,
    NTILE(4) OVER (ORDER BY SUM(amount) DESC) AS quartile,
    CASE 
        WHEN NTILE(4) OVER (ORDER BY SUM(amount) DESC) = 1 THEN 'Premium'
        WHEN NTILE(4) OVER (ORDER BY SUM(amount) DESC) = 2 THEN 'Gold'
        WHEN NTILE(4) OVER (ORDER BY SUM(amount) DESC) = 3 THEN 'Silver'
        ELSE 'Bronze'
    END AS segment
FROM sales
GROUP BY customer_id
order BY customer_id

-- Find mid-level customers.
SELECT *FROM (
    SELECT customer_id,SUM(amount) AS total_spent,
    NTILE(4) OVER (ORDER BY SUM(amount) DESC) AS quartile
    FROM sales
    GROUP BY customer_id
) t
WHERE quartile in (2,3)
order by customer_id

-- Analyze bucket distribution.
SELECT quartile,COUNT(*) AS customer_count
FROM (
    SELECT customer_id,
    NTILE(4) OVER (ORDER BY SUM(amount) DESC) AS quartile
    FROM sales
    GROUP BY customer_id
) t
GROUP BY quartile

-- Create marketing segments.
SELECT customer_id,total_spent,
CASE 
    WHEN total_spent >= 100000 THEN 'VIP'
    WHEN total_spent >= 50000 THEN 'Premium'
    WHEN total_spent >= 10000 THEN 'Regular'
    ELSE 'Low Value'
    END AS marketing_segment
FROM (
    SELECT customer_id,SUM(amount) AS total_spent
    FROM sales
    GROUP BY customer_id
) t
order by customer_id

-- 10.First_value / Last_value

-- Find highest sale.
SELECT sale_id,amount,
FIRST_VALUE(amount) OVER (ORDER BY amount DESC) AS highest_sale
FROM sales

-- Find lowest sale.
SELECT sale_id,amount,
LAST_VALUE(amount) OVER (
        ORDER BY amount DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
) AS lowest_sale
FROM sales

-- Compare each sale with highest.
SELECT sale_id,amount,
FIRST_VALUE(amount) OVER (ORDER BY amount DESC) - amount AS diff_from_highest
FROM sales

-- Compare each sale with lowest.
SELECT sale_id,amount,amount - LAST_VALUE(amount) OVER (
    ORDER BY amount 
    ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
) AS diff_from_lowest
FROM sales

-- Find highest sale per store.
SELECT sale_id,store_id,amount,
FIRST_VALUE(amount) OVER (
PARTITION BY store_id 
ORDER BY amount DESC
) AS highest_sale_store
FROM sales

-- Find lowest sale per store.
SELECT sale_id,store_id,amount,
LAST_VALUE(amount) OVER (
    PARTITION BY store_id 
    ORDER BY amount 
    ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
) AS lowest_sale_per_store
FROM sales

-- Compare category performance.
SELECT p.category,SUM(s.amount) AS total_revenue,
FIRST_VALUE(SUM(s.amount)) OVER (
    ORDER BY SUM(s.amount) DESC
) AS highest_revenue
FROM sales s
JOIN products p 
ON s.product_id = p.product_id
GROUP BY p.category

-- Find best customer per store.
WITH t AS (
    SELECT store_id,customer_id,SUM(amount) AS total_spent,
    RANK() OVER (
        PARTITION BY store_id 
        ORDER BY SUM(amount) DESC
    ) AS rnk
    FROM sales
    GROUP BY store_id, customer_id
)
SELECT store_id,customer_id AS best_customer,total_spent
FROM t
WHERE rnk = 1

-- Find worst performing category.
SELECT p.category,SUM(s.amount) AS total_revenue
FROM sales s
JOIN products p 
ON s.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue 
FETCH FIRST 1 ROW ONLY

-- Analyze gap between best and worst.
WITH t AS (
    SELECT p.category,SUM(s.amount) AS total_revenue
    FROM sales s
    JOIN products p 
    ON s.product_id = p.product_id
    GROUP BY  p.category
)
SELECT 
    MAX(total_revenue) AS best_revenue,
    MIN(total_revenue) AS worst_revenue,
    MAX(total_revenue) - MIN(total_revenue) AS gap
FROM t

--11.Data Analysis

-- Find daily sales.
select sale_date,sum(amount) as daily_sales from sales
group by sale_date
 
-- Find monthly sales.
SELECT TO_CHAR(sale_date, 'YYYY-MM') AS month,
SUM(amount) AS monthly_sales FROM sales
GROUP BY TO_CHAR(sale_date, 'YYYY-MM')
ORDER BY month

-- Find weekend sales.
select sale_date,sum(amount) as Weekend_sales from sales
where to_char(sale_date,'dy') in('sat','sun')
group by sale_date 
order by sale_date

-- Find first sale date.
SELECT MIN(sale_date) AS first_sale
FROM sales

-- Find last sale date.
SELECT MAX(sale_date) AS last_sale
FROM sales

-- Find sales in specific month.
SELECT *
FROM sales
WHERE TO_CHAR(sale_date, 'YYYY-MM') = '2025-03'

-- Find sales growth month-wise.
SELECT month,total_sales,
total_sales - LAG(total_sales) OVER (ORDER BY month) AS growth
FROM (
    SELECT TO_CHAR(sale_date, 'YYYY-MM') AS month,SUM(amount) AS total_sales
    FROM sales
    GROUP BY TO_CHAR(sale_date, 'YYYY-MM')
)

-- Find inactive customers (30 days).
SELECT customer_id 
FROM customers
WHERE customer_id NOT IN (
    SELECT customer_id
    FROM sales
    WHERE sale_date >= (
        SELECT MAX(sale_date) FROM sales) - 30
)

-- Find repeat customers.
SELECT customer_id,COUNT(*) AS orders
FROM sales
GROUP BY customer_id
HAVING COUNT(*) > 1
order by customer_id
  
-- Find sales trend.
SELECT TO_CHAR(sale_date, 'YYYY-MM-DD') AS day,SUM(amount) AS sales FROM sales
GROUP BY day
ORDER BY day
