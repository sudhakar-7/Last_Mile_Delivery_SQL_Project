# Last-Mile Delivery Operations Analytics

**MySQL Business Analytics Project | Innomatics Research Labs**

QuickRoute Logistics is a last-mile delivery company that runs a delivery fleet and a driver team across several delivery zones. In this project I act as a Data Analyst for the Operations team: I build a MySQL database from an ER diagram, load the data, and use SQL to understand delivery demand, customer behaviour, delivery performance and resource use.

---

## Table of Contents

1. [Project Structure](#project-structure)
2. [Dataset](#dataset)
3. [Database Schema](#database-schema)
4. [How to Run](#how-to-run)
5. [Analysis Coverage](#analysis-coverage)
6. [Key Findings](#key-findings)
7. [Known Issues and Fixes](#known-issues-and-fixes)
8. [Tools Used](#tools-used)
9. [Author](#author)

---

## Project Structure

| File | Description |
|---|---|
| `sql_project.sql` | Database setup, data cleaning, keys, Sprint 3 and Sprint 4 queries |
| `SQL_Datasets.zip` | The 5 source CSV files (customers, orders, deliveries, drivers, vehicles) |
| `ER_Diagram.png` | ER diagram of the database |
| `Last_Mile_Delivery_Analytics_9_slides.pptx` | Project presentation |
| `Last_Mile_Delivery_Services_documentation.pdf` | Project brief with sprints and objectives |
| `README.md` | This file |

---

## Dataset

| Table | Rows | Columns | Description |
|---|---:|---:|---|
| `customers` | 400 | 7 | Customer profile, zone, preferred time slot, customer type |
| `orders` | 3,000 | 8 | Order date, zone, package weight, service type, priority, value |
| `deliveries` | 3,500 | 10 | Driver, vehicle, status, attempts, distance and duration |
| `drivers` | 80 | 6 | Hire date, rating, employment type, active flag |
| `vehicles` | 50 | 7 | Vehicle type, fuel, payload, depot, last service date |

Total: 7,030 rows across 5 tables.

---

## Database Schema

![ER Diagram](ER_Diagram.png)

**Relationships**

| Parent (1) | Child (N) | Foreign key |
|---|---|---|
| `customers` | `orders` | `orders.customer_id` |
| `orders` | `deliveries` | `deliveries.order_id` |
| `drivers` | `deliveries` | `deliveries.driver_id` |
| `vehicles` | `deliveries` | `deliveries.vehicle_id` |

Every delivery links one order, one driver and one vehicle. A customer can be traced to their deliveries through `orders`.

**Constraints added by the script:** 5 primary keys (`customer_id`, `order_id`, `delivery_id`, `driver_id`, `vehicle_id`) and 4 foreign keys (`fk_orders_customers`, `fk_deliveries_orders`, `fk_deliveries_drivers`, `fk_deliveries_vehicles`).

---

## How to Run

**Requirements:** MySQL 8.x and MySQL Workbench.

1. Unzip `SQL_Datasets.zip` to get the 5 CSV files.
2. Create and select the database:
   ```sql
   CREATE DATABASE last_mile_delivery;
   USE last_mile_delivery;
   ```
3. Import each CSV into a table with the same name (`customers`, `orders`, `deliveries`, `drivers`, `vehicles`) using **Table Data Import Wizard** in MySQL Workbench.
4. Run the rest of `sql_project.sql` from top to bottom. It will:
   - set the correct data types with `ALTER TABLE ... MODIFY COLUMN`
   - convert empty `actual_delivery_date` values to `NULL`
   - add primary and foreign keys
   - run the Sprint 3 and Sprint 4 queries
5. Check the import: row counts should be 400, 3,000, 3,500, 80 and 50.

---

## Analysis Coverage

| Sprint | Topic | Status in `sql_project.sql` |
|---|---|---|
| 1 | Business and data understanding (ER diagram reasoning) | Done (see project brief) |
| 2 | Database design and data import | Done |
| 3 | Basic exploration (8 queries) | Done |
| 4.1 | Understand Delivery Demand | Done |
| 4.2 | Understand Customer Order Behaviour | Done |
| 4.3 | Evaluate Delivery Performance | Done |
| 4.4 | Driver and Vehicle Performance | Not yet in the script |
| 4.5 | Identify Delivery Problems | Not yet in the script |

**What the queries cover**

- **Demand:** orders by zone (count and percentage), Express demand by zone, service type and priority comparisons, monthly and weekday trends, order value by customer type.
- **Customer behaviour:** top customers by orders and value, one-time vs repeat customers, spend above the average customer, unique and repeat customers by zone, Business vs Individual, monthly active customers.
- **Delivery performance:** completion rate, rescheduled and failed deliveries by zone, priority and service type, monthly problem deliveries.

---

## Key Findings

These figures were computed directly from the CSV files and match what the SQL queries return.

**Basics**
- 400 customers, 3,000 orders, 3,500 delivery records.
- 5 service types: Standard, Next Day, Economy, Express, Same Day.
- 75 of 80 drivers are active. 6 vehicle types: Cargo Bike, Truck, Car, Motorbike, Van, Electric Van.
- Total order value is about 7.52 million, with an average order value of about 2,507 and an average package weight of about 25.09 kg.

**Delivery demand**
- There are 20 delivery zones. `ZONE0005` is the busiest with 240 orders (8.0% of all orders), followed by `ZONE0013` (197) and `ZONE0018` (190).
- Orders are spread evenly across service types (582 to 620 each) and across High, Urgent and Normal priority (972 to 1,035 each).
- The busiest month is July 2024 with 128 orders. Data covers January 2022 to December 2024.

**Customer behaviour**
- 397 of 400 customers (99.25%) have ordered more than once. Only 3 customers ordered once.
- Individual customers are 273 of 400 and place 2,050 orders worth about 5.08 million. Business customers are 127 of 400 and place 950 orders worth about 2.44 million.
- Business customers have a slightly higher average order value (about 2,573 vs 2,477).

**Delivery performance**
- Delivery status split: Delivered 2,581, Rescheduled 318, Pending 306, Failed 295.
- Completion rate is **73.74%** of delivery records. Pending, Failed and Rescheduled are not the same thing, so they should be reviewed separately.
- `ZONE0005` also has the most Failed deliveries (25). `ZONE0016` has the most Rescheduled deliveries (31).
- Economy service has the most Failed deliveries (75).
- 149 deliveries needed a second attempt and 16 needed a third.
- Distance and duration are very similar across service types (about 16 km and 47 minutes).

---

## Known Issues and Fixes

Please review these before submitting or presenting.

| # | Issue | Fix |
|---|---|---|
| 1 | The average and min/max delivery duration queries use `TIMESTAMPDIFF(MINUTE, assigned_date, actual_delivery_date)`. Both columns are `DATE` values, so the result is in multiples of 1,440 minutes. | Use the recorded column: `AVG(delivery_duration_min)` (about 47.2 minutes overall), or use `DATEDIFF` for days. |
| 2 | The monthly Failed deliveries query selects `MONTH(actual_delivery_date)` but groups by `MONTH(assigned_date)`. Failed deliveries have no actual delivery date. | Select `MONTH(assigned_date)` to match the `GROUP BY`. |
| 3 | The query for the service type with the most orders is missing `DESC` in `ORDER BY`. | Add `DESC` so the highest count appears first. |
| 4 | `is_active` is stored as `Yes` / `No`. The query uses `'yes'`. | It works because MySQL string comparison is case-insensitive by default, but use `'Yes'` to be explicit. |
| 5 | Sprints 4.4 and 4.5 are not in the SQL script yet. | Add driver, vehicle and delivery-problem queries (for example deliveries per driver with `JOIN drivers`, and `WHERE delivery_attempt > 1`). |
| 6 | 925 orders have no delivery record, and some orders have more than one delivery record (949 orders). | Mention this when explaining results, and use `COUNT(DISTINCT order_id)` when you need orders rather than delivery records. |

---

## Tools Used

- MySQL 8 and MySQL Workbench
- SQL (joins, aggregates, subqueries, `CASE`, date functions)
- Microsoft PowerPoint for the presentation

---

## Author

**Sudhakar Vankadaru**
Data Science, Innomatics Research Labs
