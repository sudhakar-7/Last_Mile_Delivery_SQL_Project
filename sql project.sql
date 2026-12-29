CREATE DATABASE last_mile_delivery;

use last_mile_delivery;


show tables ;
select * from orders limit 3 ;
ALTER TABLE Orders
MODIFY COLUMN order_id VARCHAR(20),
MODIFY COLUMN customer_id VARCHAR(20),
MODIFY COLUMN order_date DATE,
MODIFY COLUMN delivery_zone_id VARCHAR(20),
MODIFY COLUMN package_weight_kg DECIMAL(5,2),
MODIFY COLUMN service_type VARCHAR(20),
MODIFY COLUMN priority VARCHAR(10),
MODIFY COLUMN total_value DECIMAL(10,2);

select * from deliveries limit 3 ;
SELECT *
FROM deliveries
WHERE actual_delivery_date = '';
UPDATE deliveries
SET actual_delivery_date = NULL
WHERE actual_delivery_date = '';
ALTER TABLE deliveries
MODIFY COLUMN delivery_id VARCHAR(20),
MODIFY COLUMN order_id VARCHAR(20),
MODIFY COLUMN driver_id VARCHAR(20),
MODIFY COLUMN vehicle_id VARCHAR(20),
MODIFY COLUMN assigned_date DATE,
MODIFY COLUMN actual_delivery_date DATE,
MODIFY COLUMN status VARCHAR(20),
MODIFY COLUMN delivery_attempt TINYINT,
MODIFY COLUMN distance_km DECIMAL(6,2),
MODIFY COLUMN delivery_duration_min INT;



ALTER TABLE drivers
MODIFY COLUMN driver_id VARCHAR(20),
MODIFY COLUMN driver_name VARCHAR(100),
MODIFY COLUMN hire_date DATE,
MODIFY COLUMN rating DECIMAL(3,2),
MODIFY COLUMN employment_type VARCHAR(20),
MODIFY COLUMN is_active VARCHAR(3);

ALTER TABLE customers
MODIFY COLUMN customer_id VARCHAR(20),
MODIFY COLUMN customer_name VARCHAR(20),
MODIFY COLUMN city VARCHAR(50),
MODIFY COLUMN delivery_zone_id VARCHAR(10),
MODIFY COLUMN preferred_time_slot VARCHAR(20),
MODIFY COLUMN customer_type VARCHAR(20),
MODIFY COLUMN account_since DATE;

ALTER TABLE vehicles
MODIFY COLUMN vehicle_id VARCHAR(10),
MODIFY COLUMN vehicle_type VARCHAR(20),
MODIFY COLUMN fuel_type VARCHAR(20),
MODIFY COLUMN max_payload_kg DECIMAL(7,2),
MODIFY COLUMN depot VARCHAR(10),
MODIFY COLUMN last_service_date DATE,
MODIFY COLUMN is_active VARCHAR(3);


ALTER TABLE customers
ADD PRIMARY KEY (customer_id);

ALTER TABLE Orders
ADD PRIMARY KEY (order_id);

ALTER TABLE drivers
ADD PRIMARY KEY (driver_id);

ALTER TABLE vehicles
ADD PRIMARY KEY (vehicle_id);

ALTER TABLE deliveries
ADD PRIMARY KEY (delivery_id);


ALTER TABLE Orders
ADD CONSTRAINT fk_orders_customers
FOREIGN KEY (customer_id)
REFERENCES customers(customer_id);

ALTER TABLE deliveries
ADD CONSTRAINT fk_deliveries_orders
FOREIGN KEY (order_id)
REFERENCES Orders(order_id);

ALTER TABLE deliveries
ADD CONSTRAINT fk_deliveries_drivers
FOREIGN KEY (driver_id)
REFERENCES drivers(driver_id);

ALTER TABLE deliveries
ADD CONSTRAINT fk_deliveries_vehicles
FOREIGN KEY (vehicle_id)
REFERENCES vehicles(vehicle_id);

SELECT * FROM CUSTOMERS;
SELECT * FROM DELIVERIES;
SELECT * FROM DRIVERS;
SELECT * FROM ORDERS;
SELECT * FROM vehicles;


-- Sprint 3: Basic Analysis / Data Exploration
-- Write SQL queries to answer the following basic questions. The purpose of this sprint is to become
-- familiar with the database before moving into objective-based analysis.

-- 1.	What is the total number of customers?
SELECT COUNT(*) AS total_customers
FROM customers;

-- 2.	What is the total number of orders?
SELECT COUNT(*) AS total_orders
FROM orders;

-- 3.	What is the total number of deliveries?
SELECT COUNT(*) AS total_deliveries
FROM deliveries;

-- 4.	What are the different service types available?
SELECT DISTINCT service_type
FROM orders;

-- 5.	How many drivers are currently active?
SELECT COUNT(is_active) AS active_drivers
FROM drivers
WHERE is_active = 'yes';

-- 6.	What are the different vehicle types?
SELECT DISTINCT vehicle_type
FROM vehicles;

-- 7.	What is the total order value?
SELECT SUM(total_value) as total_order_value
FROM ORDERS;

-- 8.	What is the average package weight?
SELECT AVG(package_weight_kg) as average_package_weight
FROM ORDERS;


-- Sprint 4: Objective-Based Analysis
-- For each objective, understand the business requirement, formulate your own analytical questions, 
-- determine the required data, write multiple meaningful SQL queries, interpret the results, and record your business insights.

-- 4.1 Understand Delivery Demand

-- Business Objective: The Operations team wants to understand where and how delivery orders are being generated.

-- Things to Consider While Analyzing:

-- ●	Compare the number of orders across delivery zones.

-- Which delivery zones generate the highest number of orders?
SELECT
    delivery_zone_id,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY delivery_zone_id
ORDER BY total_orders DESC;
-- What percentage of total orders comes from each delivery zone?
SELECT delivery_zone_id , count(order_id) as total_orders,
round(count(order_id) * 100.0/( SELECT COUNT(*) FROM ORDERS),2)
 AS order_percentage
 FROM ORDERS
 group by delivery_zone_id
 order by total_orders desc;
 -- Which delivery zones have the highest demand for Express services?
 SELECT delivery_zone_id as Delivery_zones, count(order_id) AS Express_Highest_demand
 FROM ORDERS
 WHERE service_type = 'Express'
 group by Delivery_zones
 order by Express_Highest_demand desc;

-- ●	Compare orders across different service types.

-- Which service type receives the highest number of orders?
SELECT service_type, count(order_id) AS Highest_number_of_orders
FROM ORDERS
GROUP BY service_type 
order by Highest_number_of_orders;

-- Which service type has the highest average order value?
SELECT service_type, avg(total_value) As Highest_avg_order_value
FROM ORDERS
group by service_type
order by Highest_avg_order_value desc;

-- Which delivery zones generate the most orders for each service type?
SELECT delivery_zone_id, service_type,count(order_id) AS most_orders
FROM ORDERS
group by delivery_zone_id,service_type
order by delivery_zone_id, most_orders desc;

-- ●	Compare orders based on priority.
-- Which priority level receives the highest number of orders?
SELECT priority, count(order_id) as highest_number_of_orders FROM ORDERS
GROUP BY priority
order by highest_number_of_orders desc;

-- Which delivery zones generate the most High-priority orders?
SELECT delivery_zone_id as Delivery_zones , count(order_id) as High_prio_orders FROM ORDERS
where priority = 'High'
group by Delivery_zones
order by Delivery_zones, High_prio_orders desc;

-- Does average order value differ across priority levels?
SELECT priority, count(order_id) as total_orders,
round(avg(total_value),2) as avg_order_values
 FROM ORDERS
 group by priority
 order by avg_order_values desc;
 
 -- ●	Examine how order volume changes over time
 
 -- How many orders are placed each month?
 SELECT
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY
    YEAR(order_date),
    MONTH(order_date)
ORDER BY
    order_year,
    order_month;
    
-- Which month has the highest number of orders?
SELECT
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY
    YEAR(order_date),
    MONTH(order_date)
ORDER BY total_orders DESC
LIMIT 1;

-- Which days of the week receive the most orders?
SELECT
    DAYNAME(order_date) AS order_day,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY DAYNAME(order_date), DAYOFWEEK(order_date)
ORDER BY total_orders DESC;

-- ●  Look at order value across different groups.

-- Which customer type contributes the highest order value?
SELECT
    c.customer_type,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_value) AS total_order_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_type
ORDER BY total_order_value DESC;

-- Which customers generate the highest total order value?
SELECT
    customer_id,
    COUNT(order_id) AS total_orders,
    SUM(total_value) AS total_order_value
FROM orders
GROUP BY customer_id
ORDER BY total_order_value DESC
LIMIT 10;

-- 4.2 Understand Customer Order Behaviour
-- Business Objective: The Customer team wants to understand how customers are using the delivery service.
-- Things to Consider While Analyzing:

-- ●	Compare customers based on the number of orders they place.

-- Which customers have placed the highest number of orders?
SELECT
    customer_id,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY customer_id
ORDER BY total_orders DESC;

-- How many customers have placed only one order?
SELECT
    COUNT(*) AS one_time_customers
FROM (
    SELECT
        customer_id
    FROM orders
    GROUP BY customer_id
    HAVING COUNT(order_id) = 1
) AS customer_orders;

-- What percentage of customers are repeat customers?
SELECT
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM customers), 2
    ) AS repeat_customer_percentage
FROM (
    SELECT customer_id
    FROM orders
    GROUP BY customer_id
    HAVING COUNT(order_id) > 1
) AS repeat_customers;

-- ●	Identify customers with higher total order value.

-- Which customers generate the highest total order value?
SELECT
    customer_id,
    COUNT(order_id) AS total_orders,
    SUM(total_value) AS total_order_value
FROM orders
GROUP BY customer_id
ORDER BY total_order_value DESC
LIMIT 10;

-- Which customers spend more than the average customer spending?
SELECT
    customer_id,
    SUM(total_value) AS total_spending
FROM orders
GROUP BY customer_id
HAVING SUM(total_value) > (
    SELECT AVG(customer_total)
    FROM (
        SELECT SUM(total_value) AS customer_total
        FROM orders
        GROUP BY customer_id
    ) AS customer_spending
)
ORDER BY total_spending DESC;


-- ●	Compare customer activity across delivery zones.

-- Which delivery zones have the highest number of unique customers?
SELECT
    delivery_zone_id,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM orders
GROUP BY delivery_zone_id
ORDER BY unique_customers DESC;

-- Which zones have the highest number of repeat customers?
SELECT
    delivery_zone_id,
    COUNT(*) AS repeat_customers
FROM (
    SELECT
        delivery_zone_id,
        customer_id
    FROM orders
    GROUP BY delivery_zone_id, customer_id
    HAVING COUNT(order_id) > 1
) AS zone_customer_orders
GROUP BY delivery_zone_id
ORDER BY repeat_customers DESC;

-- ●  Look at differences between business and individual customers.
-- How many Business and Individual customers are registered?
SELECT
    customer_type,
    COUNT(customer_id) AS total_customers
FROM customers
GROUP BY customer_type;

-- Which customer type generates the highest total order value?
SELECT
    c.customer_type,
    SUM(o.total_value) AS total_order_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_type
ORDER BY total_order_value DESC;

-- ●	Examine customer ordering patterns over time.
-- How many unique customers place orders each month?
SELECT
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    COUNT(DISTINCT customer_id) AS active_customers
FROM orders
GROUP BY
    YEAR(order_date),
    MONTH(order_date)
ORDER BY
    order_year,
    order_month;
-- How many orders does each customer place every month?
SELECT
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    customer_id,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY
    YEAR(order_date),
    MONTH(order_date),
    customer_id
ORDER BY
    order_year,
    order_month,
    total_orders DESC;
    
-- 4.3 Evaluate Delivery Performance
-- Business Objective: The Operations team wants to understand how well deliveries are being completed.
-- Things to Consider While Analyzing:

-- ● 1 Compare delivery outcomes across different zones (zone information is on the orders table,
-- so you will need to connect orders and deliveries).

-- What is the total number of delivery records?
SELECT
    COUNT(delivery_id) AS total_deliveries
FROM deliveries;

-- What is the delivery completion rate?
SELECT
    COUNT(CASE
        WHEN status = 'Delivered' THEN 1
    END) AS delivered_records,

    COUNT(*) AS total_records,

    ROUND(
        COUNT(CASE
            WHEN status = 'Delivered' THEN 1
        END) * 100.0 / COUNT(*), 2
    ) AS completion_rate
FROM deliveries;

-- ● 2 Examine delivery duration.

-- Which delivery zones have the highest number of rescheduled deliveries?
SELECT
    o.delivery_zone_id,
    COUNT(d.delivery_id) AS rescheduled_deliveries
FROM orders o
JOIN deliveries d
    ON o.order_id = d.order_id
WHERE d.status = 'Rescheduled'
GROUP BY o.delivery_zone_id
ORDER BY rescheduled_deliveries DESC;

-- Which delivery zones have the highest number of failed deliveries?
SELECT
    o.delivery_zone_id,
    COUNT(d.delivery_id) AS failed_deliveries
FROM orders o
JOIN deliveries d
    ON o.order_id = d.order_id
WHERE d.status = 'Failed'
GROUP BY o.delivery_zone_id
ORDER BY failed_deliveries DESC;



-- ●	Compare delivery outcomes by status (Delivered, Failed, Pending, Rescheduled) — these are not a
--  simple success/failure split, so consider what each status actually represents.

-- What is the overall average delivery duration?
SELECT
    ROUND(
        AVG(
            TIMESTAMPDIFF(
                MINUTE,
                assigned_date,
                actual_delivery_date
            )
        ), 2
    ) AS avg_delivery_minutes
FROM deliveries
WHERE status = 'Delivered'
  AND assigned_date IS NOT NULL
  AND actual_delivery_date IS NOT NULL;
  
  -- What are the minimum and maximum delivery durations?
  SELECT
    MIN(
        TIMESTAMPDIFF(
            MINUTE,
            assigned_date,
            actual_delivery_date
        )
    ) AS minimum_minutes,

    MAX(
        TIMESTAMPDIFF(
            MINUTE,
            assigned_date,
            actual_delivery_date
        )
    ) AS maximum_minutes

FROM deliveries
WHERE status = 'Delivered'
  AND assigned_date IS NOT NULL
  AND actual_delivery_date IS NOT NULL;
  
-- ● Identify areas with higher delivery activity or poorer outcomes.

-- Which zones experience the most Rescheduled deliveries?
SELECT
    o.delivery_zone_id,
    COUNT(d.delivery_id) AS rescheduled_deliveries
FROM orders o
JOIN deliveries d
    ON o.order_id = d.order_id
WHERE d.status = 'Rescheduled'
GROUP BY o.delivery_zone_id
ORDER BY rescheduled_deliveries DESC;

-- Which priority levels have the highest number of Failed deliveries?
SELECT
    o.priority,
    COUNT(d.delivery_id) AS failed_deliveries
FROM orders o
JOIN deliveries d
    ON o.order_id = d.order_id
WHERE d.status = 'Failed'
GROUP BY o.priority
ORDER BY failed_deliveries DESC;

-- Which service types have the highest number of Failed deliveries?
SELECT
    o.service_type,
    COUNT(d.delivery_id) AS failed_deliveries
FROM orders o
JOIN deliveries d
    ON o.order_id = d.order_id
WHERE d.status = 'Failed'
GROUP BY o.service_type
ORDER BY failed_deliveries DESC;

-- ●	Compare delivery performance over time.

-- How does the number of Failed deliveries change monthly?
SELECT
    YEAR(assigned_date) AS delivery_year,
    MONTH(actual_delivery_date) AS delivery_month,
    COUNT(delivery_id) AS failed_deliveries
FROM deliveries
WHERE status = 'Failed'
  AND assigned_date IS NOT NULL
GROUP BY
    YEAR(assigned_date),
    MONTH(assigned_date)
ORDER BY
    delivery_year,
    delivery_month; 

-- Which months experience the highest number of delivery problems?
SELECT
    YEAR(assigned_date) AS delivery_year,
    MONTH(assigned_date) AS delivery_month,

    COUNT(delivery_id) AS problem_deliveries

FROM deliveries
WHERE status IN ('Failed', 'Rescheduled')
  AND assigned_date IS NOT NULL
GROUP BY
    YEAR(assigned_date),
    MONTH(assigned_date)
ORDER BY problem_deliveries DESC;