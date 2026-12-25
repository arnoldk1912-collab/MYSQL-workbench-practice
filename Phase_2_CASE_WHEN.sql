-- ============================================================
-- Phase 2 - GROUP BY / Aggregates
-- File: Phase_2_CASE_WHEN.sql
-- Goal: Count and sum per group, order the groups, and limit output
-- DB:   Northwind (postgres@5432@northwind)
-- ============================================================


-- ------------------------------------------------------------
-- Query 1 - Order count per ship country
-- Goal:   How many orders each ship country has
-- Rule:   COUNT(orderid) counts non-NULL orderid values; it is not COUNT(*).
--         The two differ only when a column can be NULL.
-- Expect: One row per distinct shipcountry, highest count first
-- ------------------------------------------------------------
SELECT
    shipcountry,
    COUNT(orderid) AS order_count
FROM salesorder
GROUP BY
    shipcountry
ORDER BY
    COUNT(orderid) DESC;


-- ------------------------------------------------------------
-- Query 2 - Revenue per product category
-- Goal:   Total revenue for every category, highest first
-- Rule:   Revenue per order line = unitprice * qty * (1 - discount).
--         SUM adds those line totals, so a category total is the sum of
--         all of its lines across all orders.
-- Expect: One row per category; categories with no orders drop out
-- ------------------------------------------------------------
SELECT
    c.categoryname,
    ROUND(SUM(od.unitprice * od.qty * (1 - od.discount)), 2) AS total_revenue
FROM category AS c
INNER JOIN product AS p
    ON c.categoryid = p.categoryid
INNER JOIN orderdetail AS od
    ON p.productid = od.productid
GROUP BY
    c.categoryname
ORDER BY
    total_revenue DESC;


-- ------------------------------------------------------------
-- Query 3 - Top 5 employees by total freight
-- Goal:   The 5 employees with the highest total freight charged
-- Rule:   Every non-aggregated selected column must appear in GROUP BY,
--         or the query is invalid.
-- Expect: 5 rows; employees with no orders drop out (INNER JOIN)
-- ------------------------------------------------------------
SELECT
    e.empid,
    e.firstname,
    e.lastname,
    COUNT(so.orderid) AS order_count,
    ROUND(SUM(so.freight), 2) AS total_freight
FROM employee AS e
INNER JOIN salesorder AS so
    ON e.empid = so.empid
GROUP BY
    e.empid,
    e.firstname,
    e.lastname
ORDER BY
    total_freight DESC
LIMIT 5;


-- ------------------------------------------------------------
-- Query 4 - Average and total freight per shipping company
-- Goal:   Per-shipper average freight and total freight
-- Rule:   AVG(so.freight) and SUM(so.freight) both ignore NULL freight values.
-- Expect: One row per shipper that has at least one order
-- ------------------------------------------------------------
SELECT
    s.companyname,
    ROUND(AVG(so.freight), 2) AS avg_freight,
    ROUND(SUM(so.freight), 2) AS total_freight
FROM shipper AS s
INNER JOIN salesorder AS so
    ON s.shipperid = so.shipperid
GROUP BY
    s.companyname
ORDER BY
    total_freight DESC;


-- ------------------------------------------------------------
-- Query 5 - Order count per ship country per year
-- Goal:   How many orders each country had in each year
-- Rule:   Two GROUP BY columns give one row per (country, year) pair,
--         not one row per country.
-- Expect: One row per distinct (shipcountry, order_year) combination
-- ------------------------------------------------------------
SELECT
    shipcountry,
    EXTRACT(YEAR FROM orderdate) AS order_year,
    COUNT(orderid) AS order_count
FROM salesorder
GROUP BY
    shipcountry,
    EXTRACT(YEAR FROM orderdate)
ORDER BY
    shipcountry,
    order_year;


-- ============================================================
-- HAVING
-- WHERE filters rows before grouping; HAVING filters groups after grouping.
-- HAVING can use aggregate functions (COUNT/SUM/AVG); WHERE cannot.
-- ============================================================

-- ------------------------------------------------------------
-- HAVING 1 - COUNT: only countries with more than 30 orders
-- Goal:   Find countries that received more than 30 orders
-- Rule:   HAVING filters grouped countries after COUNT(orderid) is calculated.
-- Expect: One row per country that has more than 30 orders
-- ------------------------------------------------------------
SELECT
    shipcountry,
    COUNT(orderid) AS order_count
FROM salesorder
GROUP BY
    shipcountry
HAVING
    COUNT(orderid) > 30
ORDER BY
    order_count DESC;


-- ------------------------------------------------------------
-- HAVING 2 - SUM: only countries whose total freight exceeds 5000
-- Goal:   Find countries whose total freight exceeds 5000
-- Rule:   HAVING applies the SUM(freight) condition after grouping.
-- Expect: One row per country whose total freight exceeds 5000
-- ------------------------------------------------------------
SELECT
    shipcountry,
    ROUND(SUM(freight), 2) AS total_freight,
    COUNT(orderid) AS order_count
FROM salesorder
GROUP BY
    shipcountry
HAVING
    SUM(freight) > 5000
ORDER BY
    total_freight DESC;


-- ------------------------------------------------------------
-- HAVING 3 - two conditions: at least 10 orders and average freight above 100
-- Goal:   Find countries that meet both order-count and average-freight thresholds
-- Rule:   HAVING combines aggregate conditions with AND after grouping.
-- Expect: One row per country with at least 10 orders and average freight above 100
-- ------------------------------------------------------------
SELECT
    shipcountry,
    COUNT(orderid) AS order_count,
    ROUND(AVG(freight), 2) AS avg_freight
FROM salesorder
GROUP BY
    shipcountry
HAVING
    COUNT(orderid) >= 10
    AND AVG(freight) > 100
ORDER BY
    avg_freight DESC;


-- ------------------------------------------------------------
-- Query 9 - Freight tier count
-- Goal:   Bucket orders by freight and count orders in each tier
-- Rule:   CASE assigns each row to a tier before COUNT(*) groups those rows.
-- Expect: One row for each freight tier represented by the data
-- ------------------------------------------------------------
SELECT
    CASE
        WHEN freight > 100 THEN 'High'
        WHEN freight >= 50 THEN 'Medium'
        ELSE 'Low'
    END AS freight_tier,
    COUNT(*) AS order_count
FROM salesorder
GROUP BY
    freight_tier;


-- ------------------------------------------------------------
-- Query 10 - Freight tier summary
-- Goal:   Summarize order count and average freight for each freight tier
-- Rule:   AVG(freight) excludes NULL freight values.
-- Expect: One row per tier, ordered by average freight highest first
-- ------------------------------------------------------------
SELECT
    CASE
        WHEN freight > 100 THEN 'High'
        WHEN freight >= 50 THEN 'Medium'
        ELSE 'Low'
    END AS freight_tier,
    COUNT(orderid) AS order_count,
    ROUND(AVG(freight), 2) AS avg_freight
FROM salesorder
GROUP BY
    freight_tier
ORDER BY
    avg_freight DESC;


-- ------------------------------------------------------------
-- Query 11 - Order count by domestic/international zone
-- Goal:   Compare orders shipped to the USA with all other orders
-- Rule:   CASE labels each order as domestic or international before grouping.
-- Expect: One row per ship zone, highest order count first
-- ------------------------------------------------------------
SELECT
    CASE
        WHEN s.shipcountry = 'USA' THEN 'Domestic'
        ELSE 'International'
    END AS ship_zone,
    COUNT(s.orderid) AS order_count
FROM customer AS c
INNER JOIN salesorder AS s
    ON c.custid = s.custid::INT
GROUP BY
    ship_zone
ORDER BY
    order_count DESC;


-- ------------------------------------------------------------
-- Query 12 - Cheap and expensive orders per employee
-- Goal:   Count total orders and split them into freight tiers by employee
-- Rule:   COUNT(CASE ...) counts rows for which the CASE expression returns 1
--         and ignores rows that return NULL.
-- Expect: One row per employee, ordered by employee ID
-- ------------------------------------------------------------
SELECT
    empid,
    COUNT(orderid) AS total_order,
    COUNT(CASE WHEN freight < 50 THEN 1 END) AS cheap_orders,
    COUNT(CASE WHEN freight >= 50 THEN 1 END) AS expensive_orders
FROM salesorder
GROUP BY
    empid
ORDER BY
    empid;


-- ------------------------------------------------------------
-- Query 13 - USA and non-USA orders per employee
-- Goal:   Count total, USA, and non-USA orders for each employee
-- Rule:   Conditional COUNT expressions count only matching ship-country rows.
-- Expect: One row per employee, highest total order count first
-- ------------------------------------------------------------
SELECT
    e.empid,
    e.firstname,
    COUNT(s.orderid) AS total_orders,
    COUNT(CASE WHEN s.shipcountry = 'USA' THEN 1 END) AS usa_orders,
    COUNT(CASE WHEN s.shipcountry <> 'USA' THEN 1 END) AS non_usa_orders
FROM employee AS e
INNER JOIN salesorder AS s
    ON e.empid = s.empid
GROUP BY
    e.empid,
    e.firstname
ORDER BY
    total_orders DESC;


-- ------------------------------------------------------------
-- Query 14 - Revenue by category and discount status
-- Goal:   Calculate total, full-price, and discounted revenue per category
-- Rule:   Revenue is quantity * unit price * (1 - discount).
--         CASE routes full-price and discounted lines into separate totals.
-- Expect: One row per category, highest total revenue first
-- ------------------------------------------------------------
SELECT
    c.categoryname,
    ROUND(SUM(od.qty * od.unitprice * (1 - od.discount)), 2) AS total_revenue,
    ROUND(SUM(CASE WHEN od.discount = 0 THEN od.qty * od.unitprice * (1 - od.discount) ELSE 0 END), 2) AS fullprice_revenue,
    ROUND(SUM(CASE WHEN od.discount > 0 THEN od.qty * od.unitprice * (1 - od.discount) ELSE 0 END), 2) AS discounted_revenue
FROM category AS c
INNER JOIN product AS p
    ON c.categoryid = p.categoryid
INNER JOIN orderdetail AS od
    ON p.productid = od.productid
GROUP BY
    c.categoryname
ORDER BY
    total_revenue DESC;


-- ------------------------------------------------------------
-- Query 15 - Revenue for selected orders
-- Goal:   Calculate total, full-price, and discounted revenue for selected orders
-- Rule:   WHERE limits the result to the listed order IDs before SUM aggregates.
-- Expect: One aggregate row for the selected orders
-- ------------------------------------------------------------
SELECT
    ROUND(SUM(qty * unitprice * (1 - discount)), 2) AS total_revenue,
    ROUND(SUM(CASE WHEN discount = 0 THEN qty * unitprice * (1 - discount) ELSE 0 END), 2) AS fullprice_revenue,
    ROUND(SUM(CASE WHEN discount > 0 THEN qty * unitprice * (1 - discount) ELSE 0 END), 2) AS discounted_revenue
FROM orderdetail
WHERE
    orderid IN (10285, 10292, 10301, 10302);


-- ------------------------------------------------------------
-- Query 16 - Line count for selected orders
-- Goal:   Count total, full-price, and discounted lines for selected orders
-- Rule:   COUNT(CASE ...) counts matching lines; WHERE limits the order IDs.
-- Expect: One aggregate row with counts for the selected orders
-- ------------------------------------------------------------
SELECT
    COUNT(qty * unitprice * (1 - discount)) AS total_lines,
    COUNT(CASE WHEN discount = 0 THEN 1 END) AS fullprice_lines,
    COUNT(CASE WHEN discount > 0 THEN 1 END) AS discounted_lines
FROM orderdetail
WHERE
    orderid IN (10285, 10292, 10301, 10302);


-- ------------------------------------------------------------
-- Query 17 - Discount flags for selected orders
-- Goal:   Show order IDs and discount flags for selected orders
-- Rule:   CASE returns 1 for discounted lines and NULL for full-price lines.
-- Expect: One row per matching order-detail line
-- ------------------------------------------------------------
SELECT
    orderid,
    discount,
    CASE
        WHEN discount > 0 THEN 1
    END AS flag
FROM orderdetail
WHERE
    orderid IN (10285, 10292, 10301);


-- ------------------------------------------------------------
-- Query 18 - Discounted line count for selected orders
-- Goal:   Count discounted order-detail lines for selected orders
-- Rule:   COUNT(CASE ...) counts only rows for which discount is greater than 0.
-- Expect: One aggregate row
-- ------------------------------------------------------------
SELECT
    COUNT(CASE WHEN discount > 0 THEN 1 END) AS discounted_lines
FROM orderdetail
WHERE
    orderid IN (10285, 10292, 10301, 10302);

-- ------------------------------------------------------------
-- Query 19 - Fill missing ship regions
-- Goal:   Preview ship regions and replace NULL values with 'Unknown'
-- Rule:   COALESCE returns 'Unknown' only when shipregion is NULL.
-- Expect: Up to 10 sales-order rows with a region_filled value
-- ------------------------------------------------------------
SELECT orderid, shipregion,
       COALESCE(shipregion, 'Unknown') AS region_filled
FROM salesorder
LIMIT 10;
