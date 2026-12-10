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