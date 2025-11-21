use modelcarsdb;
-- task 1-1
select count(employeenumber) as total_number_of_employees from employees;
-- task 1-2
select * from employees  
where lastname is not null and firstname is not null;
-- task 1-3
select count(employeenumber), jobtitle from employees 
group by jobtitle;
-- task 1-4
select employeenumber,firstname,lastname,reportsto from employees 
where reportsTo is null;
-- task 1-5
select e.employeenumber,sum(p.amount) as total_sales from employees e 
join customers c on e.employeenumber=c.salesrepemployeenumber
join payments p on p.customernumber = c.customernumber
group by employeenumber;
-- task 1-6
select e.employeenumber,sum(p.amount) as total_sales from employees e 
join customers c on e.employeenumber=c.salesrepemployeenumber
join payments p on p.customernumber = c.customernumber
group by employeenumber
order by 2 limit 1;
-- task 1-7
select e.employeenumber,e.firstname,e.lastname,avg(p.amount) as average_amounts from employees e,payments p
 where  avg(p.amount)>(select avg(p.amount) from payments p);
 /* INTERPRETATION:
 - Total Number of Employees
Returns the overall headcount (e.g., 23 employees), giving a snapshot of company size.
- Employees with Complete Names
Filters out incomplete records, ensuring data quality by listing only employees with both first and last names.
- Employee Count by Job Title
Shows how many employees hold each role (e.g., most are Sales Reps), helping assess team structure and staffing balance.
- Employees Without a Manager
Identifies top-level executives (e.g., CEO or VP) who don’t report to anyone — useful for understanding the org chart.
- Total Sales by Employee
Reveals how much revenue each sales rep has generated — key for performance evaluation and incentive planning.
- Lowest-Performing Sales Rep
Highlights the employee with the least total sales, signaling a need for support, training, or reassignment.
- Employees with Above-Average Payment 
Intended to find employees managing higher-than-average payment volumes.*/
 -- task 2-1
SELECT o.customerNumber,c.customerName,ROUND(AVG(od.quantityOrdered * od.priceEach), 2) AS avgOrderAmount
FROM orders o 
JOIN orderdetails od ON o.orderNumber = od.orderNumber
JOIN customers c ON o.customerNumber = c.customerNumber
GROUP BY o.customerNumber, c.customerName; 
-- task 2-2
SELECT MONTH(orderDate) AS orderMonth,YEAR(orderDate) AS orderYear,COUNT(*) AS totalOrders
FROM orders
GROUP BY YEAR(orderDate), MONTH(orderDate)
ORDER BY orderYear, orderMonth;
-- task 2-3
SELECT orderNumber,orderDate,status
FROM orders
WHERE status = 'Pending';
-- task 2-4
SELECT o.orderNumber,o.orderDate,o.status,c.customerName,c.contactLastName, c.contactFirstName,c.phone,c.city
FROM orders o
JOIN customers c ON o.customerNumber = c.customerNumber;
-- TASK	 2-5
SELECT orderNumber,customerNumber,orderDate,status
FROM orders
ORDER BY orderDate DESC LIMIT 10;
-- task 2-6
SELECT orderNumber,ROUND(SUM(quantityOrdered * priceEach), 2) AS totalSales
FROM orderdetails
GROUP BY orderNumber;
-- task 2-7
SELECT orderNumber,ROUND(SUM(quantityOrdered * priceEach), 2) AS totalSales
FROM orderdetails
GROUP BY orderNumber
ORDER BY totalSales DESC LIMIT 1;
-- TASK 2-8
SELECT o.orderNumber,o.orderDate,od.productCode,od.quantityOrdered, od.priceEach,ROUND(od.quantityOrdered * od.priceEach, 2) AS lineTotal
FROM orders o
JOIN orderdetails od ON o.orderNumber = od.orderNumber
ORDER BY o.orderNumber;
-- TASK 2-9
SELECT p.productCode,p.productName,SUM(od.quantityOrdered) AS totalQuantityOrdered
FROM products p
JOIN orderdetails od ON p.productCode = od.productCode
GROUP BY p.productCode, p.productName
ORDER BY totalQuantityOrdered DESC LIMIT 10;
-- TASK 2-10
SELECT o.orderNumber,c.customerName,o.status,ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS totalRevenue
FROM  orders o
JOIN orderdetails od ON o.orderNumber = od.orderNumber
JOIN customers c ON o.customerNumber = c.customerNumber
GROUP BY o.orderNumber, c.customerName, o.status;
-- TASK 2-11
SELECT o.orderNumber,ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS totalRevenue
FROM orders o
JOIN orderdetails od ON o.orderNumber = od.orderNumber
GROUP BY o.orderNumber
ORDER BY totalRevenue DESC;
-- TASK 2-12
SELECT o.orderNumber,o.orderDate,p.productCode, p.productName,p.productLine,od.quantityOrdered,od.priceEach,ROUND(od.quantityOrdered * od.priceEach, 2) AS lineTotal
FROM orders o
JOIN orderdetails od ON o.orderNumber = od.orderNumber
JOIN products p ON od.productCode = p.productCode
ORDER BY o.orderNumber;
-- TASK 2-13
SELECT orderNumber,orderDate,requiredDate,shippedDate, DATEDIFF(shippedDate, requiredDate) AS delayDays
FROM orders
WHERE shippedDate > requiredDate;
-- TASK 2-14
SELECT od1.productCode AS product1,od2.productCode AS product2,COUNT(*) AS timesOrderedTogether
FROM orderdetails od1
JOIN orderdetails od2 ON od1.orderNumber = od2.orderNumber 
AND od1.productCode < od2.productCode
GROUP BY od1.productCode, od2.productCode
ORDER BY timesOrderedTogether DESC LIMIT 10;
-- TASK 2-15
SELECT o.orderNumber,ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS totalRevenue
FROM orders o
JOIN orderdetails od ON o.orderNumber = od.orderNumber
GROUP BY o.orderNumber
ORDER BY totalRevenue DESC LIMIT 10;
-- TASK 2-16
DELIMITER //
CREATE TRIGGER reduce_credit_limit
AFTER INSERT ON orderdetails
FOR EACH ROW
BEGIN
    DECLARE order_total DECIMAL(10,2);

   SELECT SUM(quantityOrdered * priceEach)
    INTO order_total
    FROM orderdetails
    WHERE orderNumber = NEW.orderNumber;

   
    UPDATE customers
    SET creditLimit = creditLimit - order_total
    WHERE customerNumber = (
        SELECT customerNumber
        FROM orders
        WHERE orderNumber = NEW.orderNumber
    );
END//
DELIMITER ;
-- TASK 2-17
 CREATE TABLE product_quantity_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    productCode VARCHAR(15),
    orderNumber INT,
    oldQuantity INT,
    newQuantity INT,
    actionType VARCHAR(10),
    logTime TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO orderdetails (orderNumber, productCode, quantityOrdered, priceEach, orderLineNumber)
VALUES (10123, 'S10_1678', 5, 95.70, 1);
UPDATE orderdetails
SET quantityOrdered = 15
WHERE orderNumber = 10124 AND productCode = 'S18_2248';
/* INTERPRETATIONS:
- Average Order Amount per Customer
Shows how much each customer typically spends per order — useful for segmenting high- vs. low-value clients.
- Monthly Order Volume
Reveals order trends over time; peak months may indicate seasonal demand or successful campaigns.
- Pending Orders
Lists orders not yet shipped — critical for operations to prioritize fulfillment and avoid delays.
- Orders with Customer Details
Combines order and customer info — helpful for customer service, tracking, and reporting.
- Most Recent Orders
Displays the 10 latest orders — useful for monitoring current activity and customer engagement.
- Total Sales per Order
Calculates revenue per order — helps identify large transactions and average order value.
- Highest-Value Order
Highlights the single most profitable order — useful for recognizing major deals or key clients.
- Order Details with Line Totals
Breaks down each order into product-level sales — essential for invoice generation and analysis.
- Top 10 Most Frequently Ordered Products
Identifies bestsellers — ideal for inventory planning and promotional focus.
- Total Revenue per Order with Customer Info
Combines financial and customer data — useful for revenue attribution and client profiling.
- Orders Ranked by Revenue
Ranks all orders by total value — helps spot high-impact transactions.
- Orders with Full Product Details
Provides a comprehensive view of what was sold, when, and to whom — great for audits and reporting.
- Delayed Shipments
Flags orders shipped after their required date — useful for improving logistics and customer satisfaction.
- Frequently Ordered Product Pairs
Reveals common product combinations — ideal for bundling or cross-sell strategies.
- Top 10 Most Profitable Orders
Lists the highest-revenue orders — useful for executive reporting and sales recognition.
- Trigger: Reduce Customer Credit Limit After Order
Automatically deducts the order total from the customer’s credit limit — enforces financial controls.
- Trigger: Log Product Quantity Changes
Tracks inventory changes on insert/update — supports audit trails and inventory accuracy.*/



