-- Active: 1796768376594@@127.0.0.1@5432@northwind
-- ============================================================
-- Phase 1 — JOINs
-- File: Phase_1_joins.sql
-- Goal: combine rows from two tables on a shared key, and choose the
--       join type from the question — keep every left row, or only matches
-- DB: Sakila
-- ============================================================

-- LEFT JOIN  = "give me everything on the left, and tell me what matched (or NULL)."
-- INNER JOIN = "give me only the pairs that actually exist."
--
-- So the choice is driven by the request, not preference:
--   1. If the request says "all films" / "all customers" / "every language" — you need LEFT.
--      INNER would drop rows and your count would be wrong.
--   2. If the request is "only movies that have a DVD" or "only customers who paid" — INNER is correct,
--      because you genuinely don't want non-matches.
--   3. If you'd end up adding WHERE i.inventory_id IS NOT NULL to a LEFT JOIN, you've turned it into
--      an INNER JOIN anyway. Pick the one that matches the intent, not the one that survives a cleanup.

-- ------------------------------------------------------------
-- Task 1 — Inventory copies for films 1 and 14 (INNER JOIN)
-- Goal: one row per physical copy for films 1 and 14, with the film title
-- Rule: INNER JOIN keeps only pairs that exist, so a film with no copy
--       would disappear from the result
-- Expected: one row per matching copy for film_id 1 or 14, with no NULL inventory_id
-- ------------------------------------------------------------
SELECT
    f.film_id,
    f.title,
    i.inventory_id
FROM film f
INNER JOIN inventory i ON f.film_id = i.film_id
WHERE f.film_id IN (1, 14);

-- ------------------------------------------------------------
-- Task 2 — Same question, LEFT JOIN version
-- Goal: the same list, but every film 1 or 14 must stay even if it has no copy
-- Rule: LEFT JOIN keeps all film rows; a film with no matching copy gets
--       NULL in the inventory columns
-- Expected: one row per film/copy, plus a row with NULL inventory_id for any film 1 or 14 that has no copy
-- ------------------------------------------------------------
SELECT
    f.film_id,
    f.title,
    i.inventory_id
FROM film f
LEFT JOIN inventory i ON f.film_id = i.film_id
WHERE f.film_id IN (1, 14);

-- ------------------------------------------------------------
-- Task 3 — Films per language
-- Goal: one row per language with the number of films in it
-- Rule: LEFT JOIN from language to film so a language with zero films is still counted (as 0)
-- Expected: every language with its film count, including 0 where applicable
-- ------------------------------------------------------------
SELECT
    l.language_id,
    l.name,
    COUNT(f.film_id)
FROM language l
LEFT JOIN film f ON l.language_id = f.language_id
GROUP BY
    l.language_id,
    l.name;

-- ------------------------------------------------------------
-- Task 4 — Mainstream languages (50 or more films)
-- Goal: one row per language with at least 50 films, showing the film count
-- Rule: WHERE filters rows before grouping;
--       HAVING filters groups after aggregation (COUNT(f.film_id) >= 50)
-- Expected: languages whose film count is 50 or more, ordered by language_id descending
-- ------------------------------------------------------------
SELECT
    l.language_id,
    l.name,
    COUNT(f.film_id) AS Film_count
FROM language l
LEFT JOIN film f ON l.language_id = f.language_id
GROUP BY
    l.language_id,
    l.name
HAVING COUNT(f.film_id) >= 50
ORDER BY l.language_id DESC;

-- ------------------------------------------------------------
-- Task 5 — Active customers with 10 or more rentals
-- Goal: one row per active customer with their total rental count, keeping only customers above 10 rentals
-- Rule: WHERE filters rows before grouping (c.active = 1);
--       HAVING filters groups after aggregation (COUNT(r.rental_id) >= 10)
-- Expected: active customers with 10 or more rentals, one row each, highest count first
-- ------------------------------------------------------------
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(r.rental_id) AS Total_rentals
FROM customer c
JOIN rental r ON c.customer_id = r.customer_id
WHERE c.active = 1
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING COUNT(r.rental_id) >= 10
ORDER BY Total_rentals DESC;

-- ------------------------------------------------------------
-- Practice runs: same joins from the other side, then FULL JOIN
-- (nothing below belongs to Tasks 1–5 — these are experiments)
--
-- HOW TO READ A QUERY'S SHAPE (key for the comments below):
--   FROM / JOIN / ON  -> which rows exist and how many (one row per match)
--   WHERE             -> deletes ROWS before any grouping happens
--   SELECT / GROUP BY -> sets the GRAIN: one output row per GROUP BY line
--   HAVING            -> deletes whole GROUPS
--   ORDER BY          -> reorders only; never adds or removes rows
-- So before running, name the grain ("one row per rental"), then check
-- whether the join fans out (1 customer -> many rentals) or collapses it.
-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- Practice 1 — RIGHT JOIN rental/customer (right side survives)
-- Goal: every rental, with the customer name when a match exists
-- Rule: RIGHT JOIN keeps every row from the right table (rental), so a rental with no customer would get NULL names
-- Expected: one row per rental — a customer with 3 rentals appears 3×, a customer with 0 rentals disappears entirely
-- ------------------------------------------------------------
SELECT
    c.first_name,
    r.rental_id
FROM customer c
RIGHT JOIN rental r ON c.customer_id = r.customer_id;

-- ------------------------------------------------------------
-- Practice 2 — LEFT JOIN rental/customer (left side survives)
-- Goal: every customer, with rental IDs where a match exists
-- Rule: LEFT JOIN keeps every row from the left table (customer), so a customer with no rental gets NULL rental_id
-- Expected: one row per customer/rental pair — a customer with 5 rentals appears 5×, not once
-- ------------------------------------------------------------
SELECT
    c.first_name,
    r.rental_id
FROM rental r
LEFT JOIN customer c ON r.customer_id = c.customer_id;

-- ------------------------------------------------------------
-- Practice 3 — RIGHT JOIN film/language (every language kept)
-- Goal: one row per language with its film count
-- Rule: RIGHT JOIN keeps every language; COUNT(f.film_id) counts non-NULL film ids only
-- Expected: one row per language — a language with zero films would show 0, not drop out of the result
-- ------------------------------------------------------------
SELECT
    l.language_id,
    l.name,
    COUNT(f.film_id)
FROM film f
RIGHT JOIN language l ON f.language_id = l.language_id
GROUP BY
    l.language_id,
    l.name;

-- ------------------------------------------------------------
-- Practice 4 — FULL JOIN film/inventory (both sides survive; errors in MySQL)
-- Goal: every film/copy pair in either direction
-- Rule: FULL JOIN is not supported by MySQL (syntax error) — this one only runs on PostgreSQL/pagila
-- Expected: NULL inventory_id = film with no copies; NULL film_id = inventory with no matching film
-- ------------------------------------------------------------

-- This one errors in MySQL on purpose: FULL JOIN is not available here.
SELECT
    f.film_id,
    f.title,
    i.inventory_id
FROM film f
FULL JOIN inventory i ON f.film_id = i.film_id;

-- ------------------------------------------------------------
-- Practice 5 — LEFT JOIN inventory, no WHERE (every film, nothing filtered)
-- Goal: one row per film/copy pair, including films with no copies
-- Rule: LEFT JOIN keeps every film, and the missing WHERE means no film is filtered out
-- Expected: sum of copies across films, plus one NULL inventory row per film with zero copies
-- ------------------------------------------------------------
SELECT
    f.film_id,
    f.title,
    i.inventory_id
FROM film f
LEFT JOIN inventory i ON f.film_id = i.film_id;

-- ------------------------------------------------------------
-- Practice 6 — payments per customer in store 2 (INNER + HAVING)
-- Goal: one row per customer in store 2 with their payment count and largest payment
-- Rule: WHERE c.store_id = 2 filters rows before grouping; HAVING COUNT(p.amount) > 30 AND MAX(p.amount) >= 10 filters groups after aggregation
-- Expected: customers with more than 30 payments and at least one payment of 10 or more, one row each
-- ------------------------------------------------------------
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(p.amount),
    MAX(p.amount)
FROM customer C
INNER JOIN payment p ON c.customer_id = p.customer_id
WHERE c.store_id = 2
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING COUNT(p.amount) > 30 AND MAX(p.amount) >= 10;

-- ------------------------------------------------------------
-- Practice 7 — same query as Practice 6 (duplicate)
-- Goal: identical result to Practice 6
-- Rule: same join, WHERE and HAVING as above — looks pasted twice, so only one needs to run
-- Expected: same row count and same values as Practice 6
-- ------------------------------------------------------------
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(p.amount),
    MAX(p.amount)
FROM customer C
INNER JOIN payment p ON c.customer_id = p.customer_id
WHERE c.store_id = 2
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING COUNT(p.amount) > 30 AND MAX(p.amount) >= 10;

-- ------------------------------------------------------------
-- Practice 8 — FULL JOIN payment with the store filter in ON
-- Goal: one row per customer, with store-2 payments counted where they match
-- Rule: the store filter is in ON, not WHERE, so customers outside store 2 still appear with NULL payments
-- Expected: every customer; COUNT = 0 and MAX = NULL for those with no store-2 payments
-- ------------------------------------------------------------
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(p.amount),
    MAX(p.amount)
FROM customer C
FULL JOIN payment p ON c.customer_id = p.customer_id AND c.store_id = 2
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name;

-- ------------------------------------------------------------
-- Query 9 — Order lines for one order (INNER JOIN chain)
-- DB: Northwind (this file's connection: postgres@5432@northwind)
--     Separate from the Sakila tasks above — salesorder/orderdetail/product
--     do not exist in sakila.
-- Goal: all line items of order 10248: order header, product, quantity, price
-- Rule: salesorder -> orderdetail -> product; every table is INNER JOINed,
--       so an order with a missing product row would drop its line
-- Expected: one row per order detail for order_id 10248
-- ------------------------------------------------------------
SELECT
    s.orderid,
    s.orderdate,
    p.productname,
    o.qty,
    o.unitprice
FROM salesorder s
INNER JOIN orderdetail o ON s.orderid = o.orderid
INNER JOIN product p     ON o.productid = p.productid
WHERE s.orderid = 10248;

-- ------------------------------------------------------------
-- Query 10 — Recent orders with customer and employee names
-- DB: Northwind (postgres@5432@northwind)
-- Goal: 5 most recent orders, each with customer and sales-rep names
-- Rule: LEFT JOIN keeps every order even if the customer/employee row is missing;
--       the filter is LIMIT, not WHERE, so no order is excluded
-- Expected: 5 rows, newest orderdate first; NULL name if the lookup has no match
-- Note: `c.custid::text` is valid PostgreSQL — cast custid to text before joining.
--       In MySQL the same cast is `CAST(c.custid AS CHAR)`, and if the types
--       already match you can drop it and just write `= c.custid`
-- ------------------------------------------------------------
SELECT
    s.orderid,
    s.orderdate,
    c.companyname,
    e.firstname,
    e.lastname
FROM salesorder s
LEFT JOIN customer c ON s.custid = c.custid::text
LEFT JOIN employee e ON s.empid   = e.empid
ORDER BY s.orderdate DESC
LIMIT 5;

-- ------------------------------------------------------------
-- Query 11 — Order lines over 10 units with supplier (4-table INNER JOIN)
-- DB: Northwind (postgres@5432@northwind)
-- Goal: every order line with qty > 10, showing order, product, supplier, and qty
-- Rule: salesorder -> orderdetail -> product -> supplier; all INNER JOINs keep
--       only complete matches, and WHERE o.qty > 10 filters rows before output
-- Expected: 1,547 rows, one per qualifying order line
-- ------------------------------------------------------------
SELECT
    sa.orderid,
    p.productname,
    su.companyname,
    o.qty
FROM salesorder sa
INNER JOIN orderdetail o ON sa.orderid   = o.orderid
INNER JOIN product p     ON o.productid  = p.productid
INNER JOIN supplier su   ON p.supplierid = su.supplierid
WHERE o.qty > 10;

-- ------------------------------------------------------------
-- Query 12 — Customers with no orders (LEFT JOIN + IS NULL)
-- DB: Northwind (postgres@5432@northwind)
-- Goal: customers who have never placed an order
-- Rule: LEFT JOIN keeps every customer; checking the right-side PK/key
--       (WHERE s.orderid IS NULL) isolates rows with no match
-- Expected: 2 rows (custid 57 and 22), with NULL orderid
-- Note: `s.custid::INT` casts varchar custid to integer to match `c.custid`
-- ------------------------------------------------------------
SELECT
    c.custid,
    c.companyname,
    c.country,
    s.orderid
FROM customer c
LEFT JOIN salesorder s ON c.custid = s.custid::INT
WHERE s.orderid IS NULL;

-- ------------------------------------------------------------
-- Query 13 — Customers with no orders in 2008 (date filter in ON)
-- DB: Northwind (postgres@5432@northwind)
-- Goal: customers who placed zero orders during 2008
-- Rule: the 2008 date filter sits in ON (not WHERE) so customers who only
--       ordered in other years stay as NULL-padded rows for IS NULL to catch
-- Expected: 10 rows, one per customer with no 2008 orders
-- ------------------------------------------------------------
SELECT
    c.custid,
    c.companyname,
    c.country
FROM customer c
LEFT JOIN salesorder s
    ON  c.custid     = s.custid::INT
    AND s.orderdate >= '2008-01-01'
    AND s.orderdate <  '2009-01-01'
WHERE s.orderid IS NULL;

