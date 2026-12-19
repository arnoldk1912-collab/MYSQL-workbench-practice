-- ============================================================
-- Phase 2 — GROUP BY / aggregates
-- File: Phase_2_CASE_WHEN.sql
-- Goal: count and sum per group, order the groups, limit the output
-- DB: Northwind (postgres@5432@northwind)
-- ============================================================
-- ------------------------------------------------------------
-- Query 1 — Order count per ship country
-- DB: Northwind (postgres@5432@northwind)
-- Goal: how many orders each ship country has
-- Rule: COUNT(orderid) counts non-NULL orderid values; it is not COUNT(*),
--       the two differ only when a column can be NULL
-- Expected: one row per distinct shipcountry, highest count first
-- ----------------------------------------------------------
SELECT shipcountry, COUNT(orderid) AS Order_count
FROM salesorder
GROUP BY shipcountry
ORDER BY COUNT(orderid) DESC;

-- ------------------------------------------------------------
-- Query 2 — Revenue per product category
-- DB: Northwind (postgres@5432@northwind)
-- Goal: total revenue for every category, highest first
-- Rule: revenue per order line = unitprice * qty * (1 - discount); SUM()
--       adds those line totals, so a category total is the sum of all its
--       lines across all orders
-- Expected: one row per category; categories with no orders drop out
-- ----------------------------------------------------------
SELECT c.categoryname, ROUND(SUM(od.unitprice * od.qty * (1 - od.discount)), 2) AS Total_revenue
FROM category c
INNER JOIN product p ON c.categoryid = p.categoryid
INNER JOIN orderdetail od ON p.productid = od.productid
GROUP BY c.categoryname
ORDER BY Total_revenue DESC;

-- ------------------------------------------------------------
-- Query 3 — Top 5 employees by total freight
-- DB: Northwind (postgres@5432@northwind)
-- Goal: the 5 employees with the highest total freight charged
-- Rule: every non-aggregated column (empid, firstname, lastname) must be in
--       GROUP BY, otherwise the query is invalid
-- Expected: 5 rows; employees with no orders drop out (INNER JOIN)
-- ----------------------------------------------------------
SELECT e.empid, e.firstname, e.lastname, COUNT(so.orderid) AS order_count, ROUND(SUM(so.freight), 2) AS total_freight
FROM employee e
INNER JOIN salesorder so ON e.empid = so.empid
GROUP BY e.empid, e.firstname, e.lastname
ORDER BY total_freight DESC
LIMIT 5;

-- ------------------------------------------------------------
-- Query 4 — Average and total freight per shipping company
-- DB: Northwind (postgres@5432@northwind)
-- Goal: per-shipper average freight and total freight
-- Rule: AVG(so.freight) skips NULL freight values, while SUM() treats them
--       as 0, so totals agree but averages can differ when freight is NULL
-- Expected: one row per shipper that has at least one order
-- ----------------------------------------------------------
SELECT s.companyname, ROUND(AVG(so.freight), 2) AS avg_freight, ROUND(SUM(so.freight), 2) AS total_freight
FROM shipper s
INNER JOIN salesorder so ON s.shipperid = so.shipperid
GROUP BY s.companyname
ORDER BY total_freight DESC;

-- ------------------------------------------------------------
-- Query 5 — Order count per ship country per year
-- DB: Northwind (postgres@5432@northwind)
-- Goal: how many orders each country had in each year
-- Rule: two GROUP BY columns give one row per (country, year) pair,
--       not one row per country
-- Expected: one row per distinct (shipcountry, order_year) combination
-- ----------------------------------------------------------
SELECT shipcountry, EXTRACT(YEAR FROM orderdate) AS order_year, COUNT(orderid) AS order_count
FROM salesorder
GROUP BY shipcountry, EXTRACT(YEAR FROM orderdate)
ORDER BY shipcountry, order_year;
