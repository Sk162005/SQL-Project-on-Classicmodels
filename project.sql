-- 1. Get all customers along with their sales representatives (employee name).
select c.customerName,e.firstName,e.lastName from customers c join employees e 
on c.salesRepEmployeeNumber = e.employeeNumber;
 
 -- 2. List all orders with customer names.
select o.ordernumber,c.customername,o.orderdate
from orders o join customers c on o.customernumber = c.customernumber;

-- 3. Show all customers and their orders (including customers who never ordered).
select c.customerName,o.orderNumber,o.orderDate
from customers c left join orders o on c.customerNumber = o.customerNumber;

-- 4. Show all orders and payments made (include orders with no payments).
select o.orderNumber,p.checkNumber,p.amount
from orders o left join customers c on o.customerNumber = c.customerNumber left join payments p on c.customerNumber = p.customerNumber;

-- 5. List product names along with their product line
select productname,productline from products;

-- 6. Get all employees and their managers.
select employeenumber,lastname,firstname from employees group by reportsto,employeeNumber;

-- 7. Show all customers and their payment details.
select c.customernumber,c.customername,p.paymentdate,p.amount from customers c left join payments p on c.customerNumber = p.customerNumber;

-- 8. Display orders with order status and customer country.
select o.status,c.country from orders o join customers c on o.customerNumber=c.customerNumber;

-- 9. List all products that have been ordered (use orderdetails).
select p.productcode,p.productname,orderNumber from products p join orderdetails od on p.productcode = od.productcode;

-- 10. Show product name, quantity ordered, and order date.
select p.productname,od.quantityordered,o.orderdate from orderdetails od join products p on p.productCode=od.productCode join orders o on od.ordernumber=o.orderNumber;

-- 11. Find customers who have never placed any orders.
select c.customername,c.customernumber from customers c join orders o on c.customernumber=o.customerNumber 
where ordernumber is null;

-- 12. Find products that were never ordered.
select p.productcode,p.productName from products p left join orderdetails od on p.productcode = od.productcode
where od.productcode is null;

-- 13. List employees who are not assigned to any customer.
select e.employeenumber,e.lastname,e.firstname from employees e left join customers c on e.employeeNumber=c.salesRepEmployeeNumber
where c.customerNumber is null;

-- 14. Get the total number of orders per customer.
select c.customerNumber,c.customerName,count(o.orderNumber) as total_orders from customers c left join orders o on c.customerNumber = o.customerNumber
group by c.customerNumber, c.customerName;

-- 15. Find customers who made more than 3 orders.
select c.customerNumber,c.customerName,count(o.orderNumber) as total_orders from customers c join orders o on c.customerNumber = o.customerNumber
group by c.customerNumber, c.customerName having count(o.orderNumber) > 3;

-- 16. Get total sales (quantity × price) per order.
select od.ordernumber,sum(od.quantityordered * od.priceeach) as total_sales from orderdetails od
group by od.ordernumber;

-- 17. Show the highest value order for each customer.
select customerNumber,orderNumber,order_total from (select o.customerNumber,o.orderNumber,sum(od.quantityOrdered * od.priceEach) as order_total,
rank() over (partition by o.customerNumber order by sum(od.quantityOrdered * od.priceEach) desc) as rnk from orders o join orderdetails od on o.orderNumber = od.orderNumber
group by o.customerNumber, o.orderNumber) t where rnk = 1;

-- 18. Find customers whose credit limit is above the average credit limit.
select customernumber,customername,creditlimit from customers
where creditlimit > (select avg(creditlimit) from customers);

-- 19. Find products with price greater than average product price.
select productcode,productname,buyPrice from products
where buyprice > (select avg(buyprice) from products);

-- 20. List customers who have placed at least one order.
select distinct c.customernumber,c.customername from customers c join orders o on c.customernumber = o.customernumber;

-- 21. Find employees who report to the same manager as employee 1056.
select employeenumber,firstname,lastname from employees
where reportsto = (select reportsto from employees where employeenumber = 1056)
and employeenumber <> 1056;

-- 22. Get products that belong to the same product line as 'Classic Cars'.
select productcode,productname,productLine from products where productline = (select productline from products where productline = 'Classic Cars' 
limit 1);

-- 23. Find customers who have placed the maximum number of orders.
select * from (select c.customernumber,c.customername,count(o.ordernumber) as total_orders,
rank() over (order by count(o.ordernumber) desc) as rnk
from customers c join orders o on c.customernumber = o.customernumber 
group by c.customernumber, c.customername) t
where rnk = 1;

-- 24. Get the second highest credit limit among customers.
select customerNumber,customerName,creditLimit from (
    select customerNumber,customerName,creditLimit,dense_rank() over (order by creditLimit desc) as rnk from customers) t
where rnk = 2;

-- 25. Find orders with total amount greater than average order value.
select ordernumber,total_amount from(Select od.ordernumber,sum(od.quantityordered * od.priceEach) as total_amount
from orderdetails od group by od.ordernumber) t
where total_amount > (select avg(order_total)from (select sum(quantityordered * priceEach) as order_total
from orderdetails group by ordernumber) x);

-- 26. List customers who never made a payment.
select c.customernumber, c.customername from customers c left join payments p on c.customerNumber = p.customerNumber
where p.customernumber is null;

-- 27. Find products that have higher price than ALL products in a specific product line.
select productname, productline, MSRP from products
where MSRP > all(select MSRP from products where productline = 'Motorcycles');

-- 28. Find customers who made payments greater than the average payment.
select distinct c.customernumber, c.customername from customers c join payments p on c.customernumber = p.customernumber
where p.amount > (select avg(amount)from payments);

-- 29. Rank customers based on their credit limit (highest first).
select customernumber,customername,creditlimit,
rank() over (order by creditLimit desc) as credit_rank from customers;

-- 30. Assign dense rank to products based on buy price.
select productcode,productname,buyprice, dense_rank() over (order by buyPrice desc) As price_rank from products;

-- 31. Rank employees based on number of customers assigned.
select employeeNumber,firstName,lastName,customer_count,rank() over (order by customer_count desc) as emp_rank
from (select e.employeeNumber,e.firstName,e.lastName,count(c.customerNumber) as customer_count from employees e left join customers c 
on e.employeeNumber = c.salesRepEmployeeNumber group by e.employeeNumber, e.firstName, e.lastName) t;

-- 32. Find top 3 customers with highest total payments.
select c.customernumber,c.customername,sum(p.amount) as total_payments
from customers c join payments p on c.customernumber = p.customernumber
group by c.customernumber, c.customername order by total_payments desc
limit 3;

-- 33. Find the second highest payment using window functions.
select amount from(select amount,dense_rank() over (order by amount desc) As rnk from payments)t
where rnk = 2;

-- 34. Divide customers into 4 groups based on credit limit using NTILE.
select customerNumber,customerName,creditLimit,ntile(4) over (order by creditLimit desc) as credit_group from customers;

-- 35. Divide orders into 5 buckets based on total order value.
select ordernumber,total_value,ntile(5) over (order by total_value desc) as value_bucket
from (select od.ordernumber,sum(od.quantityordered * od.priceeach) as total_value from orderdetails od group by od.ordernumber)t;

-- 36. Assign quartiles to products based on price.
select productCode,productName,buyPrice,ntile(4) over (order by buyPrice) as price_quartile from products;

-- 37. Find top 25% customers based on total payments.
select * from (select c.customerNumber,c.customerName,sum(p.amount) as total_payments,ntile(4) over (order by sum(p.amount) desc) as quartile
from customers c join payments p on c.customerNumber = p.customerNumber group by c.customerNumber, c.customerName) t
where quartile = 1;

-- 38. For each customer, show total orders, total payment, and rank based on total payment.
select c.customerNumber,c.customerName,count(DISTINCT o.orderNumber) as total_orders,sum(p.amount) as total_payment,
rank() over (order by sum(p.amount) desc) as payment_rank from customers c left join orders o on c.customerNumber = o.customerNumber
left join payments p on c.customerNumber = p.customerNumber group by c.customerNumber,c.customerName;

-- 39. Find the most valuable customer in each country.
with customer_payments as(select c.customerNumber,c.customerName,c.country,sum(p.amount) as total_payment
from customers c join payments p on c.customerNumber = p.customerNumber group by c.customerNumber,c.customerName,c.country)
select * from (select *,rank() over (partition by country order by total_payment desc) as rnk from customer_payments) t
where rnk = 1;

-- 40. For each product line, find top 2 most expensive products.
select productline,productcode,productname,buyprice
from (select productline,productcode,productname,buyprice,rank() over (partition by productline order by buyprice desc) as price_rank from products) ranked_products
where price_rank <= 2;

-- 41. Find customers whose total payments are in top 10%.
select customerNumber,customerName,total_payments from (
    select c.customerNumber,c.customerName,SUM(p.amount) as total_payments,ntile(10) over (order by sum(p.amount) desc) as percentile_group
    from customers c join payments p on c.customerNumber = p.customerNumber group by c.customerNumber, c.customerName) ranked
where percentile_group = 1;

-- 42. Find employees managing customers with highest total sales.
select e.employeeNumber,e.firstName,e.lastName,sum(customer_sales.total_payments) as total_sales_managed from employees e join customers c 
on e.employeeNumber = c.salesRepEmployeeNumber join (select customerNumber,SUM(amount) as total_payments from payments group by customerNumber)customer_sales 
on c.customerNumber = customer_sales.customerNumber group by e.employeeNumber, e.firstName, e.lastName order by total_sales_managed desc;

-- 43. Get running total of payments for each customer (window function).
select customerNumber,paymentDate,amount,sum(amount) over (PARTITION BY customerNumber order by paymentDate) as running_total from payments;

-- 44. Find customers whose payment is above their country average.
select customerNumber,customerName,country,total_payments from (select c.customerNumber,c.customerName,c.country,sum(p.amount) as total_payments,
avg(sum(p.amount)) over (partition by c.country) as country_avg from customers c join payments p on c.customerNumber = p.customerNumber
group by c.customerNumber, c.customerName, c.country) t
where total_payments > country_avg;

-- 45. For each order, assign rank based on order value within that customer.
select customerNumber,orderNumber,order_total,rank() over (partition by customerNumber order by order_total desc) as order_rank
from (select o.customerNumber,o.orderNumber,sum(od.quantityOrdered * od.priceEach) as order_total from orders o join orderdetails od 
on o.orderNumber = od.orderNumber group by o.customerNumber, o.orderNumber) t;
