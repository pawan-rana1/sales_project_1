create database project1;
use project1;
-- sales SQL 
select * from sales;
-- changing the date format

set sql_safe_updates =0; /* we can update without using where clause if on we have to use the where clasuse*/

update sales
set purchase_date = str_to_date(purchase_Date, '%d-%m-%Y');  -- use capital Y as 4 digit year is there 

alter table sales
modify purchase_date DATE;

-- time format
update sales
set time_of_purchase = str_to_date(time_of_purchase, '%H:%i:%s');
alter table sales
modify time_of_purchase time;


--
-- Q1 what are the top five most selling products ?
-- 


select product_name, sum(quantity) as quantity_sold
from sales
where status = 'delivered'
group by product_name
order by quantity_sold DESC;
-- limit 5;


--
-- Q2 Which products are most frequently cancelled ?
-- 


select product_name, count(*) as cancelled_items
from sales
where status = 'cancelled'
group by product_name 
order by cancelled_items DESC
limit 5;


--
-- Q3 At what time is the highest number of purchases ?
-- 


select 
	case
		when hour(time_of_purchase) < 11 then 'morning'
        when hour(time_of_purchase) < 17 then 'afternoon'
        when hour(time_of_purchase) < 21 then 'evening'
        else 'night' 
	end as peak_time, 
count(*) as purchases
from sales
group by peak_time;


--
-- Q4 Top 5 highest spending customers ?
--


select customer_name,customer_id,sum(quantity*price) as price1
from sales 
where status='delivered'  --  use when you want only the delivered ones;
group by customer_name,customer_id
order by price1 DESC
limit 5;


--
-- Q5 Which product categories generate the highest values ?
--


select product_category, FORMAT(sum(quantity*price), 0, 'en_IN') as value
from sales
where status = 'delivered'
group by product_category 
order by value DESC
limit 5;


--
-- Q6 What is the return/cancellation rate per product category ?
--


select product_category , count(*) as total_orders,
/* count doesnt work here because the status = "returned" returns logical value 0 or 1*/
sum(status = 'returned') as returned_orders,  
sum(status = 'cancelled') as cancelled_orders,
sum(status = 'returned')/count(*) as return_rate,
sum(status = 'cancelled')/count(*) as cancel_rate
from sales 
group by product_category;


--
-- Q7 What is the preferred payment mode?
--


select payment_mode, count(*) as preferred_payment
from sales
-- where status = 'delivered'
group by payment_mode
order by preferred_payment DESC;


--
-- Q8 how does age group affect purchasing behaviour
--


select 
 case 
  when customer_age<20 then 'teen'
  when customer_age<30 then '20-30'
  when customer_age<40 then '30-40'
  when customer_age<50 then '50-60'
  else 'old age'
  end as age_group,
sum(quantity * price) as total_purchase,
payment_mode AS used_payment_mode,
count(*) as 'count'
from sales
where status = 'delivered'
group by age_group,payment_mode
order by age_group;

-- -------------2nd choice--------------------

 select 
 case 
  when customer_age<20 then 'teen'
  when customer_age<30 then '20-30'
  when customer_age<40 then '30-40'
  when customer_age<50 then '50-60'
  else 'old age'
  end as age_group,
payment_mode AS used_payment_mode,
count(*) as 'count'
from sales
where status = 'delivered'
group by age_group,payment_mode
order by age_group;


--
-- Q9 What is the montly sales trend ?
--


select 
date_format(purchase_date, '%Y-%m') as monthly,
sum(quantity) as quantity,
sum(quantity * price) as sale
from sales 
where status = 'delivered'
group by monthly
order by monthly;


--
-- Q10 Are specific genders buying more specific products ?
-- 


select gender,product_category,sum(quantity) as count
from sales
where status = 'delivered'
group by product_category,gender
order by count DESC;


/* for product specific 

select gender,product_name,product_category,sum(quantity) as count
from sales
where status = 'delivered'
group by gender,product_name,product_category
order by count DESC;

*/