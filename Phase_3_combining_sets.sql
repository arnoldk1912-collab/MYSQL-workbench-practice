-- Phase 3 - Combining Sets
-- File: Phase_3_combining_sets.sql
-- Goal: Combine query results and test correlated existence checks
-- DB:   Northwind (postgres@5432@northwind)
-- ============================================================

-- ------------------------------------------------------------
-- Query 1 - Distinct customer and sales order countries
-- Goal:   Combine country values and remove duplicates
-- Rule:   UNION returns unique rows across both SELECT statements
-- Expect: One row for each distinct country
SELECT country FROM customer
UNION
SELECT shipcountry FROM salesorder;

-- ------------------------------------------------------------
-- Query 2 - All customer and sales order countries
-- Goal:   Combine country values while preserving duplicates
-- Rule:   UNION ALL retains every row from both SELECT statements
-- Expect: Country values may appear more than once
SELECT country FROM customer
UNION ALL
SELECT shipcountry FROM salesorder;

-- ------------------------------------------------------------
-- Query 3 - Distinct cities sorted alphabetically
-- Goal:   Combine customer and sales order cities
-- Rule:   UNION removes duplicate rows; ORDER BY sorts the final result
-- Expect: One row per distinct city, sorted by city
SELECT city FROM customer
UNION
SELECT shipcity FROM salesorder
ORDER BY city;

-- ------------------------------------------------------------
-- Query 4 - Create the practice_country table
-- Goal:   Create storage for country names
-- Rule:   country_name accepts VARCHAR values up to 50 characters
-- Expect: A new empty table named practice_country
CREATE TABLE practice_country (country_name VARCHAR(50));

-- ------------------------------------------------------------
-- Query 5 - Populate practice_country
-- Goal:   Store customer and sales order countries
-- Rule:   UNION ALL keeps duplicate values in the inserted result
-- Expect: practice_country contains rows from both SELECT statements
INSERT INTO practice_country(country_name)
SELECT country FROM customer
UNION ALL
SELECT shipcountry FROM salesorder;

-- ------------------------------------------------------------
-- Query 6 - View practice_country
-- Goal:   Check the countries stored in practice_country
-- Rule:   SELECT * returns every column and row in the table
-- Expect: All inserted country values
SELECT * FROM practice_country;

-- ------------------------------------------------------------
-- Query 7 - Create the practice_emp table
-- Goal:   Create storage for employee names
-- Rule:   emp_name accepts VARCHAR values up to 30 characters
-- Expect: A new empty table named practice_emp
CREATE TABLE practice_emp (emp_name VARCHAR(30));

-- ------------------------------------------------------------
-- Query 8 - Populate practice_emp
-- Goal:   Store employee first names
-- Rule:   INSERT copies each row returned by the SELECT statement
-- Expect: One practice_emp row for each employee first name
INSERT INTO practice_emp (emp_name)
SELECT firstname FROM employee

-- ------------------------------------------------------------
-- Query 9 - View practice_emp
-- Goal:   Check the employee names stored in practice_emp
-- Rule:   SELECT * returns every column and row in the table
-- Expect: All inserted employee first names
SELECT * FROM practice_emp;

-- ------------------------------------------------------------
-- Query 10 - Employees with sales orders
-- Goal:   Find employees who have at least one sales order
-- Rule:   EXISTS is true when the correlated subquery returns one or more rows
-- Expect: Employee ID and first name for employees linked to orders
SELECT empid, firstname
FROM employee e
WHERE  EXISTS (
        SELECT 1 FROM salesorder s
        WHERE s.empid = e.empid
 );

-- ------------------------------------------------------------
-- Query 11 - Shippers with sales orders
-- Goal:   Find shippers who have at least one sales order
-- Rule:   EXISTS is true when a matching sales order is found
-- Expect: Shipper ID and company name for shippers used on orders
SELECT shipperid, companyname
FROM shipper s
WHERE  EXISTS(
    SELECT 1 FROM salesorder so
    WHERE so.shipperid = s.shipperid
 );

-- ------------------------------------------------------------
-- Query 12 - Customers without sales orders
-- Goal:   Find customers who have no sales orders
-- Rule:   NOT EXISTS is true when no matching sales order exists
-- Expect: Company names for customers not linked to any order
SELECT companyname
FROM customer c 
WHERE NOT EXISTS(
    SELECT 1 FROM salesorder s 
    WHERE s.custid::INT = c.custid
 );
 