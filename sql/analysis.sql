------------------------------------------customers_table_clean------------------------------------------

create table if not exists customers_clean as
select
customer_id::integer,
initcap(trim(customer_name)) as customer_name,
lower(trim(email)) as email,
case
	when lower(trim(city)) in ('kathmandu', 'ktm','kathamandu')
            then 'Kathmandu'
    when lower(trim(city)) in ('biratnagar', 'brg')
            then 'biratnagar'
    else initcap(trim(city))      
end as city,    
REPLACE(
        REPLACE(
            REPLACE(TRIM(phone), '-', ''),
            ' ', ''
        ),
        '+977', ''
    ) AS phone,
case
when signup_date ~'^\d{4}-\d{2}-\d{2}$'
then to_date(signup_date,'YYYY-MM-DD')
when signup_date ~'^\d{2}/\d{2}/\d{4}$'
then to_date(signup_date,'DD/MM/YYYY')
when signup_date ~'^\d{2}-\d{2}-\d{4}$'
then to_date(signup_date,'MM-DD-YYYY')
when signup_date ~'^\d{4}/\d{2}/\d{2}$'
then to_date(signup_date,'YYYY/MM/DD')
else null
end as signup_date,
initcap(trim(segment)) as segment,
initcap(trim(source_channel)) as source_channel
from skillshikshya2.customers_raw;

select * from customers_clean;

create table customers_final as
select * from (select customer_id,customer_name,email,phone,city,signup_date,segment,source_channel,row_number()
over(
partition by customer_id
order by customer_id) as rn
from customers_clean) where rn=1;

select * from customers_final;
select count(customer_id) from customers_final;
select count(distinct customer_id) from customers_final;

alter table customers_final
drop column rn;

update customers_final
set
    customer_name = NULLIF(TRIM(customer_name), ''),
    email = NULLIF(TRIM(email), ''),
    phone = NULLIF(TRIM(phone), ''),
    city = NULLIF(TRIM(city), ''),
    segment = NULLIF(TRIM(segment), ''),
    source_channel = NULLIF(TRIM(source_channel), '');

select* from customers_final
order by customer_id;

------------------------------------------products_table_clean-------------------------------------------

create table if not exists products_clean as
select 
product_id :: integer,
initcap(trim(product_name)) as product_name,
case
        when lower(trim(category)) in ('electronic', 'electronics')
            then 'Electronics'
        When lower(trim(category)) in ('clothing', 'clothes')
            then 'Clothing'
        when lower(trim(category)) IN ('book', 'books')
            then 'Books'
        when lower(trim(category)) = 'beauty'
            then 'Beauty'
        when lower(trim(category)) = 'furniture'
            then 'Furniture'
        when lower(trim(category)) = 'grocery'
            then'Grocery'
        when lower(trim(category)) = 'sports'
            then'Sports'
        else null
    end as category,
replace( replace(trim(cost_price), ',', ''),'NPR ', '') as cost_price,
replace( replace(trim(selling_price), ',', ''),'NPR ', '')as selling_price,
case 
	when lower(trim(is_active)) in('n','no','noo')
	then 'No'
	when lower(trim(is_active)) in('y','yes')
	then 'Yes'
	else null
end as is_active,
case 
	when launch_date ~'^\d{4}-\d{2}-\d{2}$'
	then to_date(launch_date,'YYYY-MM-DD')
	when launch_date ~'^\d{2}/\d{2}/\d{4}$'
	then to_date(launch_date,'DD/MM/YYYY')
	when launch_date ~'^\d{2}-\d{2}-\d{4}$'
	then to_date(launch_date,'MM-DD-YYYY')
	when launch_date ~'^\d{4}/\d{2}/\d{2}$'
	then to_date(launch_date,'YYYY/MM/DD')
	else null
end as launch_date
from skillshikshya2.products_raw;

select * from products_clean;

create table products_final as
select * from (select product_id,product_name,category,cost_price,selling_price,is_active,launch_date,row_number()
over(
partition by product_id
order by product_id) as rn
from products_clean) where rn=1;

select * from products_final;
select count(product_id) from products_final;
select count( distinct product_id) from products_final;

alter table products_final
drop column rn;

update products_final
set
    product_name = NULLIF(TRIM(product_name), ''),
    category = NULLIF(TRIM(category), ''),
    cost_price = NULLIF(TRIM(cost_price), ''),
    selling_price = NULLIF(TRIM(selling_price), ''),
    is_active = NULLIF(TRIM(is_active), '');

select * from products_final
where product_name = 'Cooking Oil';


------------------------------------------orders_table_clean---------------------------------------------

create table if not exists orders_clean as
select 
order_id :: integer,
customer_id :: integer,
product_id :: integer,
case
	when quantity > 0 
	then quantity::integer
    else null
end as quantity,
case
	when nullif(trim(discount_percent), '') is null 
	then 0
    else replace(TRIM(discount_percent), '%', '')::numeric
end as discount_percent,
case 
	when order_date ~'^\d{4}-\d{2}-\d{2}$'
	then to_date(order_date,'YYYY-MM-DD')
	when order_date ~'^\d{2}/\d{2}/\d{4}$'
	then to_date(order_date,'DD/MM/YYYY')
	when order_date ~'^\d{2}-\d{2}-\d{4}$'
	then to_date(order_date,'MM-DD-YYYY')
	when order_date ~'^\d{4}/\d{2}/\d{2}$'
	then to_date(order_date,'YYYY/MM/DD')
	else null
end as order_date,
initcap(trim(order_status)) as order_status,
initcap(trim(payment_method)) as payment_method,
initcap(trim(region)) as region
from skillshikshya2.orders_raw;

select * from orders_clean;

create table orders_final as
select *from  
( select * ,row_number()
over(
partition by order_id
order by order_id) as rn
from orders_clean) where rn=1;

select * from orders_final;
select count(order_id) from orders_final;
select count( distinct order_id) from orders_final;

alter table orders_final
drop column rn;

update orders_final
set
    order_status = NULLIF(TRIM(order_status), ''),
    payment_method = NULLIF(TRIM(payment_method), ''),
    region = NULLIF(TRIM(region), '');

select * from orders_final
order by order_id;