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