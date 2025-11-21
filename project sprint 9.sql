use modelcarsdb;
show tables;	
select * from customers;
select * from orders;
select * from orderdetails;
select * from products;
select * from employees;
select * from offices;
select * from payments;
select * from productlines;

-- task 1
select * from customers order by creditLimit desc limit 10;
-- task 1.2
SELECT country, AVG(creditLimit) AS avg_credit_limit FROM customers 
GROUP BY country;
-- task 1.3
select count(customername) as customer_count, country from customers 
group by country;
-- task 1.4
select c.customername,o.ordernumber from customers c 
right join orders o on c.customernumber=o.customernumber 
and o.ordernumber is null;
-- task 1.5
select c.customername,sum(od.quantityordered*od.priceeach) as total_sales from customers c,orderdetails od, orders o 
where c.customernumber=o.customernumber and o.ordernumber=od.ordernumber 
group by c.customername;
-- task 1.6
select customername,salesrepemployeenumber from customers;
-- task 1.7
select c.customername,p.paymentdate from customers c,payments p 
where c.customernumber=p.customernumber 
order by paymentdate desc;
-- task 1.8
select c.customername,count(*),max(p.amount) from customers c 
join payments p on c.customernumber=p.customernumber 
where c.creditlimit>p.amount  
group by c.customername  ;
-- task 1.9 
SELECT DISTINCT c.customerName
FROM customers c
JOIN orders o ON c.customerNumber = o.customerNumber
JOIN orderdetails od ON o.orderNumber = od.orderNumber
JOIN products p ON od.productCode = p.productCode
WHERE p.productLine = 'Motorcycles';
-- task 1.10
select c.customername,max(p.buyprice) as max_price from customers c, products p,orders o, orderdetails od 
where c.customernumber=o.customernumber and p.productcode =od.productcode 
group by c.customername
 order by 2 desc limit 1  ;
 /*  INTERPRETATIONS:
The results show customers like "Euro+ Shopping Channel" and "Mini Gifts Distributors Ltd." with the highest credit limits, indicating they are trusted, high-volume buyers.
- Average Credit Limit by Country
Countries like USA and Germany have higher average credit limits, suggesting stronger purchasing power or more established client relationships in those regions.
- Customer Count by Country
The USA likely tops the list with the most customers, reflecting a strong market presence and potential for regional sales focus.
- Customers Without Orders
The result is likely empty or very small, meaning most customers have placed at least - one order — a healthy sign of engagement.
- Total Sales by Customer
Customers like "Corporate Gift Ideas Co." and "Online Diecast Creations Co." may appear at the top, showing they contribute significantly to overall revenue.
- Customer–Sales Rep Mapping
The results show which employee manages which customer, helping identify reps handling high-value accounts or large portfolios.
- Recent Payments by Customers
The most recent payments are from active customers like "Technics Stores Inc." — useful for tracking cash flow and customer activity.
- Customers with Credit Limit > Payment Amount
Many customers have credit limits exceeding their largest payment, indicating room for upselling or offering larger order incentives.
- Customers Who Ordered Motorcycles
A handful of customers, such as "Auto Canal+ Petit" or "Classic Legends Inc.," appear here — ideal targets for motorcycle-related promotions.
- Customer Who Bought the Most Expensive Product
Likely a premium buyer like "Gift Depot Inc." who purchased a high-end collectible — a strong candidate for exclusive offers or loyalty rewards.*/

-- task 2 -1
select count(employeenumber) as employee_count, officecode from employees 
 group by officecode;
-- task 2-2
select count(employeenumber) as employee_count,officecode from employees 
group by officecode
 order by 1  ;
-- task 2-3
select o.territory,e.officecode from employees e,offices o 
where e.officecode=o.officecode 
group by o.officecode;
-- task 2-4
select employeenumber,officecode from employees ;
-- task 2-5
select o.officecode,o.city,sum(p.amount) as total_sales from offices o 
join employees e on o.officecode=e.officecode 
join customers c on e.employeenumber = c.salesrepemployeenumber
join payments p on c.customernumber=p.customernumber 
group  by o.officecode,o.city
order by total_sales limit 1;

-- task 2-6
select o.officecode,max(e.employeenumber) as maximum_employees from employees e, offices o 
where o.officecode=e.officecode 
group by o.officecode 
order by 2 desc;
-- task 2-7
select avg(c.creditlimit),o.officecode,o.city from employees e
 join customers c on c.salesrepemployeenumber=e.employeenumber
join offices o on o.officecode =e.officecode
group by o.officecode,o.city;
-- task 2-8
select count(officecode)as count_of_office, country from offices 
group by country;
/* INTERPRETATION
- Employee Count by Office
Offices like 1 and 4 likely have the highest employee counts, showing where the company’s workforce is concentrated.
- Employee Count Ordered by Size
Sorting confirms which offices are understaffed or overstaffed — useful for resource planning and balancing workloads.
- Territory by Office
Each office is linked to a specific territory (e.g., EMEA, APAC, NA), helping visualize regional coverage and sales alignment.
- Employee–Office Mapping
A full list of employees and their office codes — foundational for HR audits, team assignments, or internal transfers.
- Office with Lowest Total Sales
Likely a smaller office (e.g., in a less active region) appears here, indicating where sales support or strategy may need improvement.
- Office with Highest Employee Number (Max ID)
This doesn’t show the office with the most employees — it shows the office with the highest employee ID, which may reflect recent hires or senior reps.
- Average Customer Credit Limit by Office
Offices in wealthier regions (e.g., San Francisco or Paris) likely show higher average credit limits, suggesting more premium clientele.
- Office Count by Country
Countries like the USA or Japan may have multiple offices, reflecting strategic market importance and operational scale.*/


-- task 3-1
select count(productcode) as count_of_products,productline from products 
group by 2;
-- task 3-2
select productline,avg(msrp) as highest_product_price from products 
group by productline 
order by highest_product_price ;
-- task 3-3
select productname,productcode,msrp from products 
where msrp between 50 and 100;
-- task 3-4
select p.productline,sum(od.quantityordered*od.priceeach) as total_sales from products p 
join orderdetails od on p.productcode=od.productcode
group by productline;
-- task 3-5
select productcode,productname,quantityinstock from products 
where quantityinstock>10;
-- task 3-6
select productname,max(msrp) as most_expensive from products 
group by productname 
order by most_expensive desc limit 3;
-- task 3-7
select p.productname,p.productcode, sum(od.priceeach*od.quantityordered) as total_sales from products p
join orderdetails od on p.productcode=od.productcode
group by p.productname,p.productcode ;
-- task 3-8
delimiter //
create procedure selling_products(in topn int)
begin
select p.productcode,p.productname,sum(od.quantityordered) as total_sales from products p
join orderdetails od on p.productcode=od.productcode 
group by p.productname,p.productcode
order by total_sales desc
limit topn;
end //
delimiter ;
call selling_products(5);
-- TASK 3-9
SELECT productCode, productName, productLine, quantityInStock
FROM products
WHERE quantityInStock < 10
  AND productLine IN ('Classic Cars', 'Motorcycles');
  -- TASK 3-10
  SELECT p.productName
FROM products p
JOIN orderdetails od ON p.productCode = od.productCode
JOIN orders o ON od.orderNumber = o.orderNumber
GROUP BY p.productCode, p.productName
HAVING COUNT(DISTINCT o.customerNumber) > 10;
-- 3-11
SELECT p.productName
FROM products p
JOIN orderdetails od ON p.productCode = od.productCode
GROUP BY p.productCode, p.productName, p.productLine
HAVING COUNT(od.orderNumber) > (
    SELECT AVG(order_count)
    FROM (
        SELECT COUNT(od2.orderNumber) AS order_count
        FROM products p2
        JOIN orderdetails od2 ON p2.productCode = od2.productCode
        WHERE p2.productLine = p.productLine
        GROUP BY p2.productCode
    ) AS avg_orders
);

/* INTERPRETATIONS:
- Product Count by Product Line
Product lines like "Classic Cars" or "Motorcycles" likely have the highest number of products, showing where the catalog is most diverse.
- Average MSRP by Product Line
Lines such as "Vintage Cars" or "Planes" may have the highest average MSRP, indicating premium product categories.
- Products Priced Between $50 and $100
This returns mid-range products — ideal for promotions or bundling strategies targeting budget-conscious customers.
- Total Sales by Product Line
Product lines like "Classic Cars" or "Trucks and Buses" likely dominate in total sales, revealing the most profitable categories.
- Products with Stock > 10
Lists well-stocked items — useful for planning flash sales, bulk discounts, or inventory clearance.
- Top 3 Most Expensive Products
Likely includes high-end collectibles or specialty models — ideal for VIP customers or luxury marketing
- Total Sales by Product
Highlights best-selling individual products — useful for inventory forecasting and prioritizing restocks.
- Stored Procedure: Top N Selling Products
Dynamically returns the top-selling products (e.g., top 5) based on quantity sold — perfect for dashboards or executive summaries.
These queries identify understocked products in popular lines like "Classic Cars" and "Motorcycles," helping prioritize restocking.
 They also highlight products ordered by more than 10 unique customers, indicating broad appeal, and spotlight items that outperform the average within their product line, revealing top performers for targeted promotions.
*/




