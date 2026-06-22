use ecom;
drop table ecom_salesdata;
select
 * from 
 ecom_salesdata;
 
/* ==========================================
   CUSTOMER ANALYSIS
========================================== */

-- 1. Top 10 Customers by Total Sales

select 
	customer_name,
    sum(sales) as total_sales
    from ecom_salesdata
    group by customer_name
    order by total_sales desc
    limit 10;


-- 2. Repeat Customer Analysis

select
    customer_name,
    count(order_id) as total_orders,
    round(sum(sales),2 )as total_sales,
    round(sum(profit),2) as total_profit
from ecom_salesdata
group by customer_name
having count(order_id) > 1
order by total_orders desc;


-- 3. Top Customer in Each Region

 with cus as(
		select
			customer_name,
            region,
            city,
            sum(sales) as total_sales,
            row_number () over(
				partition by region
                order by sum(sales) desc
            ) as rnk
            from ecom_salesdata
            group by customer_name,region,city
		)
		select
			customer_name,
            region,
            city,
            total_sales
            from cus
            where rnk=1;
/* ==========================================
   GEOGRAPHICAL ANALYSIS
========================================== */

-- 4. Top 10 Region-City Combinations by Sales

select
	region,
    city,
    sum(sales) as total_sales
    from ecom_salesdata
    group by region,city
    order by total_sales desc
    limit 10;
    
    -- 5. region wise profit analysis
    select
    region,
    round(avg(profit_margin), 2) as avg_profit_margin
from ecom_salesdata
group by  region
order by  avg_profit_margin desc;
    
/* ==========================================
   PRODUCT & CATEGORY ANALYSIS
========================================== */

-- 6. Top Categories and Sub-Categories by Sales
	select 
	category,
	sub_category,
    sum(sales) as total_sales
    from ecom_salesdata
    group by sub_category,category
    order by total_sales desc
    limit 10;

-- 7. Product Sales Ranking

	 select
    product_name,
    sum(sales) as total_sales,
    rank() over(
        order by sum(sales) desc
    ) as sales_rank
from ecom_salesdata
group by product_name;

-- 8. Top 3 Best-Selling Products in Each Category

 select *
from (
    select
        category,
        product_name,
        sum(sales) as total_sales,
        rank() over (
            partition by  category
            order by  sum(sales) desc
        ) as rnk
    from ecom_salesdata
    group by  category, product_name
) t
where rnk <= 3;
	
    
-- 9. Most Profitable Product in Each Category


select *
from (
    select
        category,
        product_name,
        sum(profit) as total_profit,
        rank() over(
            partition by category
            order by sum(profit) desc
        ) as rnk
    from ecom_salesdata
    group by category, product_name
) t
where rnk = 1;

-- 10. Loss-Making Products

	select
    product_name,
    sum(sales) as total_sales,
    sum(profit) as total_profit
from ecom_salesdata
group by product_name
having sum(profit) < 0
order by total_profit;

-- 11. Highest Selling Product by Month in each Year

with monthly_product_sales as (
    select
        year,
        month,
        product_name,
        sum(sales) as total_sales,
        rank() over(
            partition by year, month
            order by sum(sales) desc
        ) as rnk
    from ecom_salesdata
    group by year, month, product_name
)

select
    year,
    month,
    product_name,
    total_sales
from monthly_product_sales
where rnk = 1
order by year, month;

/* ==========================================
   SALES TREND ANALYSIS
========================================== */

-- 12. Highest Sales Month in each yaer

select 
	month,
    year,
    sum(sales) as total_sales
    from ecom_salesdata
    group by month,year
    order by total_sales desc
    limit 10;

-- 13. Sales Performance by Month in each year and Category


	select 
	month,
    year,
	category,
    sum(sales) as total_sales
    from ecom_salesdata
    group by month,year,category
    order by total_sales desc
    limit 10;

/* ==========================================
   PROFITABILITY ANALYSIS
========================================== */

-- 14. Discount Impact on Profit


select
    discount,
    avg(profit) as avg_profit
from ecom_salesdata
group by  discount
order by  discount;

/* ==========================================
   YEAR-WISE ANALYSIS
========================================== */

-- 15. Which year generated the highest sales?

select
    year,
    sum(sales) as total_sales
from ecom_salesdata
group by year
order by total_sales desc;


-- 16. Which year generated the highest profit?

select
    year,
    sum(profit) as total_profit
from ecom_salesdata
group by year
order by total_profit desc;


-- 17. Who was the highest spending customer in each year?

select *
from (
    select
        year,
        customer_name,
        sum(sales) as total_sales,
        rank() over(
            partition by year
            order by sum(sales) desc
        ) as rnk
    from ecom_salesdata
    group by year, customer_name
) t
where rnk = 1;


-- 18. Which product generated the highest sales in each year?

select *
from (
    select
        year,
        product_name,
        sum(sales) as total_sales,
        rank() over(
            partition by year
            order by sum(sales) desc
        ) as rnk
    from ecom_salesdata
    group by year, product_name
) t
where rnk = 1;


-- 19. Which category generated the highest sales in each year?

select *
from (
    select
        year,
        category,
        sum(sales) as total_sales,
        rank() over(
            partition by year
            order by sum(sales) desc
        ) as rnk
    from ecom_salesdata
    group by year, category
) t
where rnk = 1;


-- 20. How did sales perform across months in each year?

select
    year,
    month,
    sum(sales) as total_sales
from ecom_salesdata
group by year, month
order by year, total_sales desc;


-- 21. Which region generated the highest sales in each year?

select
    year,
    region,
    sum(sales) as total_sales
from ecom_salesdata
group by year, region
order by year, total_sales desc;