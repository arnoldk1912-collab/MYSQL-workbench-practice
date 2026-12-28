-- Phase 4 - CTEs and Subqueries
-- File: Phase_4_CTEs_and_Subqueries.sql
-- Goal: Practice reusable CTEs and aggregate comparisons
-- DB:   postgres@5432@northwind
-- ============================================================

-- ------------------------------------------------------------
-- Query 1 - Employee freight totals above 2000
-- Goal:   Use a CTE to aggregate order and freight metrics per employee
-- Rule:   Filter employees whose total freight exceeds 2000
-- Expect: Employee names with qualifying order counts and freight totals
WITH emp_freight AS (
        SELECT empid, COUNT(*) AS order_count, SUM(freight) AS total_freight
        FROM salesorder
        GROUP BY empid
    )
SELECT e.firstname, ef.order_count, ef.total_freight
FROM emp_freight ef
JOIN employee e ON e.empid = ef.empid
WHERE ef.total_freight > 2000
ORDER BY ef.total_freight DESC;

-- ------------------------------------------------------------
-- Query 2 - Employee order and freight totals
-- Goal:   Aggregate order counts and freight totals by employee ID
-- Rule:   GROUP BY empid before calculating the totals
-- Expect: One row for each employee ID represented in salesorder
SELECT empid, COUNT(*) AS order_count, SUM(freight) AS total_freight
FROM salesorder
GROUP BY empid;

-- ------------------------------------------------------------
-- Query 3 - Employees with freight totals above 2000
-- Goal:   Join employees to orders and aggregate their freight totals
-- Rule:   HAVING filters grouped results whose freight total exceeds 2000
-- Expect: Employee names with qualifying order counts and freight totals
SELECT e.firstname, COUNT(s.orderid) AS order_count, SUM(s.freight) AS total_freight
FROM employee e 
JOIN salesorder s on e.empid = s.empid
GROUP BY e.firstname
HAVING SUM(s.freight) > 2000
ORDER BY total_freight DESC;

-- ------------------------------------------------------------
-- Query 4 - Employees above average freight
-- Goal:   Compare employee freight totals with the average employee freight
-- Rule:   Use CTEs to calculate totals and their rounded average
-- Expect: Employees whose total freight exceeds the overall average
WITH emp_freight AS (                       
        SELECT empid, SUM(freight) AS total_freight
        FROM salesorder
        GROUP BY empid
    ),
    emp_avg AS (                               
        SELECT ROUND(AVG(total_freight), 2) AS avg_freight
        FROM emp_freight
    )
SELECT e.firstname, ef.total_freight, ea.avg_freight
FROM emp_freight ef
JOIN employee e ON e.empid = ef.empid
CROSS JOIN emp_avg ea
WHERE ef.total_freight > ea.avg_freight;

-- ------------------------------------------------------------
-- Query 5 - Customers above average order count
-- Goal:   Compare customer order counts with the average customer order count
-- Rule:   Use CTEs to calculate order counts and their rounded average
-- Expect: Customers whose order count exceeds the overall average
WITH cust_orders AS (
         SELECT c.custid, COUNT(s.orderid) AS order_count
         FROM salesorder s 
         JOIN customer c ON s.custid::INT = c.custid
         GROUP BY c.custid
     ),
     cust_avg AS (
          SELECT ROUND(AVG(order_count), 2) AS avg_order
          FROM cust_orders
     )
SELECT c.companyname, co.order_count, ca.avg_order
FROM cust_orders co 
JOIN customer c ON c.custid::INT = co.custid
CROSS JOIN cust_avg ca 
WHERE co.order_count > ca.avg_order
ORDER BY co.order_count DESC;

-- ------------------------------------------------------------
-- Query 6 - Shippers above average order count
-- Goal:   Compare shipper order counts with the average shipper order count
-- Rule:   Use CTEs to calculate order counts and their rounded average
-- Expect: Shippers whose order count exceeds the overall average
WITH shipper_orders AS (
             SELECT sh.shipperid, sh.companyname, COUNT(s.orderid) AS order_count
             FROM shipper sh 
             JOIN salesorder s ON sh.shipperid = s.shipperid
             GROUP BY sh.shipperid, sh.companyname
      ),
      fair_share AS (
            SELECT ROUND(AVG(order_count), 2) AS avg_order
            FROM shipper_orders
      )
SELECT sh.shipperid, sh.companyname, so.order_count, fs.avg_order
FROM shipper_orders so 
JOIN shipper sh ON sh.shipperid = so.shipperid
CROSS JOIN fair_share fs 
WHERE so.order_count > fs.avg_order;
