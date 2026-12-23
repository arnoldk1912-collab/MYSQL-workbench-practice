-- ============================================================
-- Phase 2 — GROUP BY / aggregates
-- File:   Phase_2_CASE_WHEN.sql
-- Goal:   count and sum per group, order the groups, limit the output
-- DB:     Northwind (postgres@5432@northwind)
-- ============================================================


-- ------------------------------------------------------------
-- Query 1 — Order count per ship country
-- Goal:   how many orders each ship country has
-- Rule:   COUNT(orderid) counts non-NULL orderid values; it is not COUNT(*),
--         the two differ only when a column can be NULL
-- Expect: one row per distinct shipcountry, highest count first
-- ------------------------------------------------------------
SELECT
    shipcountry,
    COUNT(orderid) AS Order_count
FROM salesorder
GROUP BY shipcountry
ORDER BY COUNT(orderid) DESC;


-- ------------------------------------------------------------
-- Query 2 — Revenue per product category
-- Goal:   total revenue for every category, highest first
-- Rule:   revenue per order line = unitprice * qty * (1 - discount); SUM()
--         adds those line totals, so a category total is the sum of all its
--         lines across all orders
-- Expect: one row per category; categories with no orders drop out
-- ------------------------------------------------------------
SELECT
    c.categoryname,
    ROUND(SUM(od.unitprice * od.qty * (1 - od.discount)), 2) AS Total_revenue 
FROM category c
INNER JOIN product p
    ON c.categoryid = p.categoryid
INNER JOIN orderdetail od
    ON p.productid = od.productid
GROUP BY c.categoryname
ORDER BY Total_revenue DESC;


-- ------------------------------------------------------------
-- Query 3 — Top 5 employees by total freight
-- Goal:   the 5 employees with the highest total freight charged
-- Rule:   every non-aggregated column (empid, firstname, lastname) must be in
--         GROUP BY, otherwise the query is invalid
-- Expect: 5 rows; employees with no orders drop out (INNER JOIN)
-- ------------------------------------------------------------
SELECT
    e.empid,
    e.firstname,
    e.lastname,
    COUNT(so.orderid) AS order_count 
    ROUND(SUM(so.freight), 2) AS total_freight
FROM employee e
INNER JOIN salesorder so
    ON e.empid = so.empid
GROUP BY
    e.empid,
    e.firstname,
    e.lastname
ORDER BY total_freight DESC
LIMIT 5;


-- ------------------------------------------------------------
-- Query 4 — Average and total freight per shipping company
-- Goal:   per-shipper average freight and total freight
-- Rule:   AVG(so.freight) skips NULL freight values, while SUM() treats them
--         as 0, so totals agree but averages can differ when freight is NULL
-- Expect: one row per shipper that has at least one order
-- ------------------------------------------------------------
SELECT
    s.companyname,
    ROUND(AVG(so.freight), 2) AS avg_freight 
    ROUND(SUM(so.freight), 2) AS total_freight
FROM shipper s
INNER JOIN salesorder so
    ON s.shipperid = so.shipperid
GROUP BY s.companyname
ORDER BY total_freight DESC;


-- ------------------------------------------------------------
-- Query 5 — Order count per ship country per year
-- Goal:   how many orders each country had in each year
-- Rule:   two GROUP BY columns give one row per (country, year) pair,
--         not one row per country
-- Expect: one row per distinct (shipcountry, order_year) combination
-- ------------------------------------------------------------
SELECT
    shipcountry,
    EXTRACT(YEAR FROM orderdate) AS order_year,
    COUNT(orderid) AS order_count 
FROM salesorder
GROUP BY
    shipcountry,
    EXTRACT(YEAR FROM orderdate)
ORDER BY shipcountry, order_year;


-- ------------------------------------------------------------
-- HAVING — filters groups after GROUP BY/aggregation
-- Rule:   WHERE filters rows before grouping, HAVING filters groups after.
--         HAVING can use aggregate functions (COUNT/SUM/AVG); WHERE cannot.
-- Expect: country groups that survive the condition, highest first
-- ------------------------------------------------------------

-- HAVING 1 — COUNT: only countries with more than 30 orders
SELECT
    shipcountry,
    COUNT(orderid) AS order_count
FROM salesorder
GROUP BY shipcountry
HAVING COUNT(orderid) > 30 
ORDER BY order_count DESC;


-- HAVING 2 — SUM: only countries whose total freight exceeds 5000
SELECT
    shipcountry,
    ROUND(SUM(freight), 2) AS total_freight,
    COUNT(orderid) AS order_count
FROM salesorder
GROUP BY shipcountry
HAVING SUM(freight) > 5000 
ORDER BY total_freight DESC;


-- HAVING 3 — two conditions: at least 10 orders AND average freight above 100
SELECT
    shipcountry,
    COUNT(orderid) AS order_count,
    ROUND(AVG(freight), 2) AS avg_freight
FROM salesorder
GROUP BY shipcountry
HAVING COUNT(orderid) >= 10 
   AND AVG(freight) > 100
ORDER BY avg_freight DESC;


-- CASE in SELECT and GROUP BY — bucket each order by freight, then count per bucket
-- Rule: group by the same expression you selected (or its alias, which PostgreSQL
--       and MySQL accept) so the grouping key matches the column you are counting
SELECT
    CASE
        WHEN freight > 100 THEN 'High'
        WHEN freight >= 50 THEN 'Medium'
        ELSE 'Low'
    END AS freight_tier,
    COUNT(*) AS order_count
FROM salesorder
GROUP BY
    freight_tier 
SELECT CASE WHEN freight > 100 THEN 'High'
            WHEN freight >= 50 THEN 'Medium'
            ELSE 'Low'
            END AS Freight_tier,
            COUNT(orderid) AS order_count,
            ROUND(AVG(freight), 2) AS avg_freight
FROM salesorder
GROUP BY freight_tier 
ORDER BY avg_freight DESC;

SELECT CASE WHEN s.shipcountry = 'USA' THEN 'Domestic'
            ELSE 'International'
            END AS ship_zone,
            COUNT(s.orderid) AS order_count
FROM customer c
INNER JOIN salesorder s ON c.custid = s.custid::INT
GROUP BY ship_zone 
ORDER BY order_count DESC;

SELECT empid, COUNT(orderid) AS total_order, 
              COUNT(CASE WHEN freight < 50 THEN 1 END) AS cheap_orders 
              COUNT(CASE WHEN freight >= 50 THEN 1 END) AS expensive_orders 
FROM salesorder
GROUP BY empid
ORDER BY empid;
                             
SELECT e.empid, e.firstname, COUNT(s.orderid) AS total_orders,
       COUNT(CASE WHEN s.shipcountry = 'USA' THEN 1 END) AS usa_orders 
       COUNT(CASE WHEN s.shipcountry <> 'USA' THEN 1 END)
FROM employee e 
INNER JOIN salesorder s ON e.empid = s.empid
GROUP BY e.empid, e.firstname
ORDER BY total_orders DESC;

SELECT c.categoryname, ROUND(SUM(od.qty * od.unitprice * (1 - od.discount)), 2) AS total_revenue,
       ROUND(SUM(CASE WHEN od.discount = 0 THEN od.qty * od.unitprice * (1 - od.discount) ELSE 0 END), 2) AS fullprice_revenue,
       ROUND(SUM(CASE WHEN od.discount > 0 THEN od.qty * od.unitprice * (1 - od.discount) ELSE 0 END), 2) AS discounted_revenue
FROM category c 
INNER JOIN product p ON c.categoryid = p.categoryid
INNER JOIN orderdetail od ON p.productid = od.productid
GROUP BY c.categoryname
ORDER BY total_revenue DESC; 
