-- Active: 1793408263933@@127.0.0.1@3306@sakila
-- ============================================================
-- Phase 0 — GROUP BY / HAVING
-- File: phase_0_Group_by_Having.sql
-- Goal: group rows by a column, count per group, then filter
--       the groups (HAVING) instead of the rows (WHERE)
-- DB: Sakila (film)
-- ============================================================

-- ------------------------------------------------------------
-- Task 1 — Films per rating
-- Goal: one row per rating, with the film count
-- Rule: GROUP BY the non-aggregated column; aggregate the rest
-- Expected: one row per distinct rating in film
-- ------------------------------------------------------------
SELECT rating, COUNT(title)
FROM film
GROUP BY rating;

-- Result: 5 rows, total 1000 films — verified (hermes_ro, sakila.film)
--   PG 194 | G 178 | NC-17 210 | PG-13 223 | R 195
-- Why it works: GROUP BY collapses rows that share a rating, so each
--   group produces one output row; COUNT(title) counts non-NULL titles
--   inside that group. film.title is NOT NULL, so here COUNT(title) equals
--   COUNT(*) — the two differ only when the column can be NULL.

-- ------------------------------------------------------------
-- Task 2 — Ratings with more than 210 films
-- Goal: same grouped counts, keeping only groups above the threshold
-- Rule: HAVING filters groups/aggregates after grouping; WHERE filters
--       rows before grouping and cannot see COUNT()
-- Expected: only the rating(s) whose film count is greater than 210
-- ------------------------------------------------------------
SELECT rating, COUNT(title) AS Total_Films
FROM film
GROUP BY rating
HAVING COUNT(title) > 210;

-- Result: 1 row — PG-13, 223 films — verified
-- Why it works: the HAVING clause is evaluated per group, so it can use
--   the aggregate COUNT(title). Moving that condition to WHERE would be
--   an error, because COUNT(title) does not exist on a single row.
-- Boundary: NC-17 has exactly 210 films and is excluded because the
--   condition is > 210; >= 210 would include it.

-- ------------------------------------------------------------
-- Task 3 — High-spending customers
-- Goal: one row per active customer with their total payments,
--       keeping only customers whose total is above 150
-- Rule: WHERE filters rows before grouping (c.active = 1);
--       HAVING filters groups after aggregation (SUM(p.amount) > 150)
-- Expected: active customers with SUM(p.amount) > 150, one row per customer
-- ------------------------------------------------------------
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    SUM(p.amount) AS Total_paid
FROM customer c
LEFT JOIN payment p ON c.customer_id = p.customer_id
WHERE c.active = 1
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING SUM(p.amount) > 150;

-- Why it works: the LEFT JOIN keeps customers with no payments, but their
--   SUM is NULL and NULL > 150 is unknown, so HAVING drops them. With
--   this filter the LEFT JOIN behaves like an INNER JOIN — it adds nothing
--   here. It only starts to matter if the threshold is 0 (or you wrap the
--   sum in COALESCE(SUM(p.amount), 0)), where customers with no payments
--   would otherwise disappear.

-- ------------------------------------------------------------
-- Task 4 — Customers whose large payments add up to more than 80
-- Goal: one row per customer with the total and average of their payments
--       that are at least 5, keeping customers above 80
-- Rule: WHERE p.amount >= 5 filters individual PAYMENT rows before
--       grouping, so small payments are excluded from the SUM/AVG;
--       HAVING SUM(p.amount) > 80 filters the grouped result
-- Expected: customers whose sum of only the >= 5 payments exceeds 80
-- ------------------------------------------------------------
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    SUM(p.amount) AS Total_paid,
    AVG(p.amount) Avg_paid
FROM customer c
LEFT JOIN payment p ON c.customer_id = p.customer_id
WHERE p.amount >= 5
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING SUM(p.amount) > 80
ORDER BY Total_paid;

-- Why it works: the filter is on the payment row, not on the customer, so
--   a customer's total counts only their large payments. Moving the same
--   condition into HAVING would instead filter the already-calculated total
--   and would keep the small payments inside the sum — a different answer.
--   ORDER BY Total_paid sorts the final groups by that alias.

-- ------------------------------------------------------------
-- Task 5 — Long films per rating
-- Goal: for each rating, the number of films and the average rental rate
--       among films of at least 90 minutes, keeping ratings with more than
--       120 such films, highest average rental first
-- Rule: WHERE length >= 90 filters rows before grouping; HAVING
--       COUNT(title) > 120 filters the groups; ORDER BY sorts the result
-- Expected: ratings with more than 120 films of length >= 90
-- ------------------------------------------------------------
SELECT
    rating,
    COUNT(title) AS Number_of_films,
    AVG(rental_rate) AS Average_rental
FROM film
WHERE length >= 90
GROUP BY rating
HAVING COUNT(title) > 120
ORDER BY AVG(rental_rate) DESC;
