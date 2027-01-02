CREATE TABLE customers (
    id INTEGER PRIMARY KEY,
    name TEXT
);

CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(id),
    amount NUMERIC,
    status TEXT
);

create index idx_orders_cid
on orders (customer_id);

INSERT INTO customers VALUES
(1, 'Jake'),
(2, 'Sam'),
(3, 'Alex'),
(4, 'Mark'),
(5, 'Priya'),
(6, 'Liam'),
(7, 'Maya'),
(8, 'Noah'),
(9, 'Rohan'),
(10, 'Chloe');

INSERT INTO orders VALUES
(1, 1, 500, 'completed'),
(2, 1, 300, 'completed'),
(3, 1, 200, 'pending'),
(4, 2, 700, 'completed'),
(5, 2, 100, 'cancelled'),
(6, 3, 900, 'completed'),
(7, 3, 400, 'completed'),
(8, 4, 250, 'pending'),
(9, 4, 150, 'cancelled'),
(10, 5, 1200, 'completed'),
(11, 5, 450, 'completed'),
(12, 5, 300, 'pending'),
(13, 6, 800, 'completed'),
(14, 6, 600, 'cancelled'),
(15, 7, 1500, 'completed'),
(16, 7, 200, 'completed'),
(17, 8, 350, 'pending'),
(18, 8, 500, 'completed'),
(19, 9, 950, 'completed'),
(20, 9, 100, 'pending'),
(21, 1, 650, 'completed'),
(23, 1, 300, 'completed'),
(22, 3, 250, 'cancelled');

-- Calculate the total spending per customer.
select c.name, sum(o.amount) as total_spending
from orders o
left join customers c on o.customer_id = c.id
group by c.id, c.name;

-- Calculate each customer's total spending, considering only completed orders.
select c.name, sum(o.amount) as total_spending
from customers c
right join (
  select * from orders where status = 'completed'
  ) o
on o.customer_id = c.id
group by c.id, c.name;

-- Find customers whose completed-order spending exceeds 1,000.
select c.name, sum(o.amount) as total_spending
from orders o
left join customers c on o.customer_id = c.id
WHERE o.status = 'completed'
group by c.id, c.name
having sum(o.amount) > 1000;


-- Find customers who have placed at least two completed orders.
select c.name as customers_with_more_than_1_completed_orders
from customers c
left join 
  (select * from orders where status = 'completed')
o on c.id = o.customer_id
group by c.id, c.name
having count(o.id) > 1;

-- Calculate the average order amount for completed orders, grouped by customer.
select c.name, CAST(avg(o.amount) as decimal(10, 2)) as average_order_amount
from customers c
right join (
  select * from orders where status = 'completed'
  ) o
on o.customer_id = c.id
group by c.id, c.name;

-- Return each customer's name, total completed spending, total pending spending, and total number of orders.
SELECT
    c.name,
    COUNT(o.id) AS total_orders,
    SUM(CASE WHEN o.status = 'completed'
        THEN o.amount ELSE 0 END) AS completed_spending,
    SUM(CASE WHEN o.status = 'pending'
        THEN o.amount ELSE 0 END) AS pending_spending
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name;

-- Find customers whose average completed order amount is greater than the overall average completed order amount across all customers
SELECT
    c.name,
    AVG(o.amount) AS customer_average
FROM customers c
JOIN orders o ON o.customer_id = c.id
WHERE o.status = 'completed'
GROUP BY c.id, c.name
HAVING AVG(o.amount) > (
    SELECT AVG(amount)
    FROM orders
    WHERE status = 'completed'
);

-- Find customers who have never placed a completed order.
SELECT c.name
FROM customers c
LEFT JOIN orders o
    ON c.id = o.customer_id
    AND o.status = 'completed'
WHERE o.id IS NULL;

-- Find customers whose total completed spending is greater than Jake's total completed spending.
Select c.name, sum(o.amount) as  total_spending
from customers c
join orders o on o.customer_id = c.id
where o.status = 'completed'
group by c.id, c.name
having sum(o.amount) > (
  select sum(amount)
  from customers c
  left join orders o on o.customer_id = c.id
  where o.status = 'completed' and c.id = 1
);

-- Find customers who have placed at least one completed order
select c.name
from customers c
where exists (
  select 1 from orders o where o.customer_id = c.id and o.status = 'completed'
);

-- Find the customer who placed the single most expensive completed order. Return their name and the order amount.
SELECT c.name, o.amount
FROM customers c
JOIN orders o ON o.customer_id = c.id
WHERE o.status = 'completed'
  AND o.amount = (
      SELECT MAX(amount) 
      FROM orders 
      WHERE status = 'completed'
  );

-- write a CTE that calculates each customer's:
-- - Total completed spending.
-- - Number of completed orders.
-- use the main query to return customers with at least two completed orders
with customers_orders as (
  select c.name, sum(o.amount) as completed_spending, count(o.id) as total_completed_orders
  from customers c
  left join orders o on o.customer_id = c.id and o.status = 'completed'
  group by c.id, c.name)

select * from customers_orders
where total_completed_orders >= 2;


-- calculate each customer's completed spending in the first CTE, calculate the overall average customer spending in the second CTE, then return customers whose spending is above that average
with customer_spending as (
  select c.name, coalesce(sum(o.amount), 0) as completed_spending
  from customers c
  left join orders o on o.customer_id = c.id and o.status = 'completed'
  group by c.id, c.name),
average_spending as (
  select avg(completed_spending) as average
  from customer_spending
  )

select * from customer_spending
where completed_spending > (
  select average from average_spending
);


-- Return names of customers who have placed completed or pending orders, without duplicates.
select c.name
from customers c
inner join orders o on o.customer_id = c.id
where o.status = 'completed'
union
select c.name
from customers c
inner join orders o on o.customer_id = c.id
where o.status = 'pending';


-- Return the same result while preserving duplicates.
select c.name
from customers c
inner join orders o on o.customer_id = c.id
where o.status = 'completed'
union all
select c.name
from customers c
inner join orders o on o.customer_id = c.id
where o.status = 'pending';


-- Return customers who have both completed and pending orders.
select c.name
from customers c
inner join orders o on o.customer_id = c.id
where o.status = 'completed'
intersect
select c.name
from customers c
inner join orders o on o.customer_id = c.id
where o.status = 'pending';


-- customers with pending orders but no completed orders.
select c.name
from customers c
inner join orders o on o.customer_id = c.id
where o.status = 'pending'
except
select c.name
from customers c
inner join orders o on o.customer_id = c.id
where o.status = 'completed';

-- Return every customer and their completed spending. Show 0 instead of NULL when they have no completed orders
select c.name, coalesce(sum(o.amount), 0) as spending
from customers c
left join orders o on o.customer_id = c.id
where o.status = 'completed'
group by c.name, c.id;

-- Return the average order amount, but safely handle the possibility of division by zero using NULLIF. Calculate it as SUM(amount) / COUNT(amount).
select sum(amount) / coalesce(count(amount), 0) as avgerage
from orders;


-- Only include customers who have at least one completed order and whose completed spending exceeds 500
select c.name,
       count(o.id) as total_orders,
       sum(case when o.status = 'completed' then o.amount else 0 end) as total_spending,
       avg(case when o.status = 'completed' then o.amount else 0 end) as avg_spending
from customers c
inner join orders o on o.customer_id = c.id
group by c.id, c.name
having sum(case when o.status = 'completed' then o.amount else 0 end) > 500;



-- rank among customer's completed orders, with the most expensive order ranked first.
SELECT
  id,
  customer_id,
  amount,
  RANK() OVER(
    PARTITION BY customer_id
    ORDER BY amount DESC
  ) AS rank
FROM orders
WHERE status = 'completed';

-- For each customer, return their completed orders alongside a running total of their spending
select
  o.id,
  o.customer_id,
  o.amount,
  sum(o.amount) over (
    PARTITION by o.customer_id
    order by o.id asc
  ) as running_total
from orders o
where o.status = 'completed';

-- calculate a rolling total that includes only the current order and the two preceding orders
select
  c.name,
  o.id,
  o.customer_id,
  o.amount,
  sum(o.amount) over (
    PARTITION by o.customer_id
    order by o.id asc
    ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
  ) as rolling_total
from orders o
inner join customers c on c.id = o.customer_id and o.status = 'completed';

-- Conventional pagination using offset if showing 3 pages at a time
SELECT *
FROM orders
order by id desc
limit 3 offset 5;

-- keyset pagination, which uses the last ID from the previous page
SELECT *
FROM orders
WHERE id < 19
ORDER BY id DESC
LIMIT 3;