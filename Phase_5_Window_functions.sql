-- Active: 1796768376594@@127.0.0.1@5432@northwind

-- ------------------------------------------------------------
-- Query 1 — Rank orders per employee by freight (ROW_NUMBER)
-- DB: Northwind (postgres@5432@northwind)
-- Goal: rank orders 10248–10257 within each employee from highest to lowest freight
-- Rule: PARTITION BY empid restarts the numbering per employee, while ORDER BY
--       freight DESC assigns rn = 1 to each employee's heaviest order
-- Expected: 10 rows, ordered by empid and rn
-- ------------------------------------------------------------
SELECT
    orderid,
    empid,
    freight,
    ROW_NUMBER() OVER (
        PARTITION BY
            empid
        ORDER BY
            freight DESC
    ) AS rn
FROM
    salesorder
WHERE
    orderid BETWEEN 10248 AND 10257
ORDER BY
    empid,
    rn;

-- ------------------------------------------------------------
-- Query 2 — Rank orders per ship country by freight (ROW_NUMBER)
-- DB: Northwind (postgres@5432@northwind)
-- Goal: rank orders 10248–10257 within each shipcountry from highest to lowest freight
-- Rule: PARTITION BY shipcountry groups the window by destination country so
--       country_rank = 1 marks the heaviest order in each country
-- Expected: 10 rows, ordered by shipcountry and country_rank
-- ------------------------------------------------------------
SELECT
    orderid,
    shipcountry,
    freight,
    ROW_NUMBER() OVER (
        PARTITION BY
            shipcountry
        ORDER BY
            freight DESC
    ) AS country_rank
FROM
    salesorder
WHERE
    orderid BETWEEN 10248 AND 10257
ORDER BY
    shipcountry,
    country_rank;

-- ------------------------------------------------------------
-- Query 3 — Top freight order per ship country (CTE + ROW_NUMBER)
-- DB: Northwind (postgres@5432@northwind)
-- Goal: return only the single highest-freight order per shipcountry in 10248–10257
-- Rule: compute ROW_NUMBER() inside a CTE first, then filter WHERE country_rank = 1
--       in the outer query (window functions cannot be filtered directly in WHERE)
-- Expected: 6 rows, one per shipcountry
-- ------------------------------------------------------------
WITH
    ranked AS (
        SELECT
            orderid,
            shipcountry,
            freight,
            ROW_NUMBER() OVER (
                PARTITION BY
                    shipcountry
                ORDER BY
                    freight DESC
            ) AS country_rank
        FROM
            salesorder
        WHERE
            orderid BETWEEN 10248 AND 10257
    )
SELECT
    orderid,
    shipcountry,
    freight
FROM
    ranked
WHERE
    country_rank = 1;

-- ------------------------------------------------------------
-- Query 4 — Top 2 most expensive products per category (CTE + JOIN + ROW_NUMBER)
-- DB: Northwind (postgres@5432@northwind)
-- Goal: find the 2 highest-priced products in each category
-- Rule: join category to product, rank by unitprice DESC per categoryname in a CTE,
--       and filter WHERE price_rank <= 2 in the outer query
-- Expected: 16 rows (2 products across each of the 8 categories)
-- ------------------------------------------------------------
WITH
    expensive_product AS (
        SELECT
            c.categoryname,
            p.productname,
            p.unitprice,
            ROW_NUMBER() OVER (
                PARTITION BY
                    c.categoryname
                ORDER BY
                    p.unitprice DESC
            ) AS price_rank
        FROM
            category c
            JOIN product p ON c.categoryid = p.categoryid
    )
SELECT
    categoryname,
    productname,
    unitprice,
    price_rank
FROM
    expensive_product
WHERE
    price_rank <= 2
ORDER BY
    categoryname,
    price_rank;

-- ------------------------------------------------------------
-- Query 5 — ROW_NUMBER vs RANK vs DENSE_RANK on tied prices
-- DB: Northwind (postgres@5432@northwind)
-- Goal: compare how ROW_NUMBER, RANK, and DENSE_RANK handle tied unitprice values
-- Rule: filter to Beverages and apply all three window functions over the same
--       PARTITION BY categoryname ORDER BY unitprice DESC window
-- Expected: 12 rows (ties at 18.00 and 14.00 show gap vs no-gap ranking)
-- ------------------------------------------------------------
SELECT
    categoryname,
    productname,
    unitprice,
    ROW_NUMBER() OVER (
        PARTITION BY
            categoryname
        ORDER BY
            unitprice DESC
    ) AS row_num,
    RANK() OVER (
        PARTITION BY
            categoryname
        ORDER BY
            unitprice DESC
    ) AS rnk,
    DENSE_RANK() OVER (
        PARTITION BY
            categoryname
        ORDER BY
            unitprice DESC
    ) AS dense_rnk
FROM
    category c
    JOIN product p ON c.categoryid = p.categoryid
WHERE
    categoryname = 'Beverages'
ORDER BY
    unitprice DESC;
