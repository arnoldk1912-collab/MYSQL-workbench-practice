# SQL Roadmap - Sakila

Goal: job-ready SQL for data analysis. Python stays paused until the Phase 6 capstone is done.
Assumption: ~1 hour, 5 days a week. Scale if needed; order does not change.

## Phase 0 - Base repair (this week)
- [x] GROUP BY and aggregates
- [x] WHERE vs HAVING (filter rows vs filter groups)
- Done when: can write a grouped count query unaided and pass 5 escalating tickets + confirm readiness

## Phase 1 - Joins done properly (weeks 1-2)
- [x] INNER JOIN
- [x] LEFT JOIN
- [x] RIGHT JOIN (learn)
- [x] FULL JOIN (skim - pagila is Postgres, so FULL OUTER JOIN works natively, no UNION needed. MySQL would need LEFT anti-join UNION RIGHT anti-join)
- [ ] SELF JOIN (learn, light) — deferred: revisit after Phase 6 completion
- [x] 3+ table joins
- [x] LEFT JOIN + IS NULL (missing data pattern)
- Done when: can answer "who never rented" and "which films have no copies" cold

## Phase 2 - Aggregation + conditional logic (weeks 3-4)
- [x] GROUP BY (tickets 1-5 done: counts per country, revenue per category, top employees by freight, per-shipper avg + total, orders per country per year)
- [x] HAVING (tickets 1-3 done: COUNT, SUM, two conditions)
- [x] CASE WHEN (go deep — rebuilt via plain-SELECT ladder: 3 plain tickets, COUNT step, SUM step, unaided transfer test per-employee split)
- [x] COALESCE / IFNULL (skim, one quick example)
- Done when: can build a summary report that filters on an aggregate

## Phase 3 - Combining sets (week 5, mostly skim)
- [x] UNION vs UNION ALL (learn, quick - when UNION ALL is the right choice)
- [x] INSERT INTO SELECT (learn, quick)
- [x] EXISTS (skim)
- Done when: know when to combine results vs join them

## Phase 4 - Multi-step queries (weeks 6-7)
- [x] CTEs WITH ... AS (go deep — 5 tickets: adapt demo, cold write, percent-of-total, winner-per-group x2 incl. 3-table join)
- [x] Subqueries (skim review only — scalar subquery in WHERE passed first write)
- Done when: can split a hard query into readable named steps

## Phase 5 - Window functions (weeks 8-9)
- [ ] ROW_NUMBER
- [ ] RANK / DENSE_RANK
- [ ] SUM() OVER
- [ ] LAG / LEAD
- Done when: can rank within a group and pull the previous row's value

## Phase 6 - Schema basics + capstone (week 10)
- [ ] CREATE TABLE
- [ ] Basic data types
- [ ] PRIMARY KEY / FOREIGN KEY
- [ ] TRUNCATE
- [ ] 10 Sakila business questions, one commented query per file, committed to git

## Current state
- Phase 0 (GROUP BY, aggregates, WHERE vs HAVING): completed
- Phase 1 (Joins done properly): completed (SELF JOIN deferred until after Phase 6)
- Phase 2 (Aggregation + conditional logic): completed (GROUP BY, HAVING, CASE WHEN, COALESCE — done Dec 23)
- Phase 3 (Combining sets): completed (UNION vs UNION ALL, INSERT INTO SELECT, EXISTS — done Dec 23)
- Phase 4 (Multi-step queries): completed (CTEs go deep 5 tickets, subqueries skim — done Dec 23)
- Phase 5 (Window functions): next up (ROW_NUMBER, RANK/DENSE_RANK, SUM() OVER, LAG/LEAD)

## Rules
- One topic at a time. No advancing until solved without help.
- Skim = one demo, one tiny task, move on. Do not drill.
- Go deep = at least 5 progressively harder tickets.
- Always ask "Do you feel ready to move on?" before checking off any phase.
- No editing the user's .sql files without asking.
- No switching to Python until Phase 6 capstone.
