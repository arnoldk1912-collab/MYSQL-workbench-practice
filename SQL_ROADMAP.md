# SQL Roadmap - Sakila

Goal: job-ready SQL for data analysis. Python stays paused until the Phase 6 capstone is done.
Assumption: ~1 hour, 5 days a week. Scale if needed; order does not change.

## Phase 0 - Base repair (this week)
- [ ] GROUP BY and aggregates
- [ ] WHERE vs HAVING (filter rows vs filter groups)
- Done when: can write a grouped count query unaided

## Phase 1 - Joins done properly (weeks 1-2)
- [ ] INNER JOIN
- [ ] LEFT JOIN
- [ ] RIGHT JOIN (learn)
- [ ] FULL JOIN (skim - MySQL needs a UNION trick)
- [ ] SELF JOIN (learn, light)
- [ ] 3+ table joins
- [ ] LEFT JOIN + IS NULL (missing data pattern)
- Done when: can answer "who never rented" and "which films have no copies" cold

## Phase 2 - Aggregation + conditional logic (weeks 3-4)
- [ ] GROUP BY (go deep)
- [ ] HAVING (go deep)
- [ ] CASE WHEN (go deep)
- [ ] COALESCE / IFNULL (skim, one quick example)
- Done when: can build a summary report that filters on an aggregate

## Phase 3 - Combining sets (week 5, mostly skim)
- [ ] UNION vs UNION ALL (learn, quick - when UNION ALL is the right choice)
- [ ] INSERT INTO SELECT (learn, quick)
- [ ] EXISTS (skim)
- Done when: know when to combine results vs join them

## Phase 4 - Multi-step queries (weeks 6-7)
- [ ] CTEs WITH ... AS (go deep)
- [ ] Subqueries (skim review only)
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
- Left join concepts 1-7: done in Left join.sql
- Masterclass L1 (store/staff): done
- Masterclass L2 (customers with no rentals): not yet completed
- Phase 0 GROUP BY: in progress

## Rules
- One topic at a time. No advancing until solved without help.
- Skim = one demo, one tiny task, move on. Do not drill.
- Go deep = 3-4 escalating tickets.
- No editing the user's .sql files without asking.
- No switching to Python until Phase 6 capstone.
