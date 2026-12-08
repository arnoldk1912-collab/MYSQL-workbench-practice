-- ========================================================
-- LESSON: The Core Rule of a LEFT JOIN
-- A LEFT JOIN returns all records from the left table, 
-- and the matched records from the right table. 
-- If there is no match, SQL returns NULL.
-- ========================================================

-- Query 1: Basic Left Join between Film and Inventory
SELECT f.film_id, f.title, i.inventory_id
FROM film f
LEFT JOIN inventory i ON f.film_id = i.film_id;


-- ========================================================
-- Query 2: Left Join with Aliased Columns for Readability
-- ========================================================
SELECT 
    f.film_id AS Film_ID, 
    f.title AS Title,
    i.inventory_id AS Inventory_ID
FROM film f
LEFT JOIN inventory i ON f.film_id = i.film_id;


-- ========================================================
-- Query 3: Filtering for Missing Data (Unstocked Films)
-- Purpose: Find films that exist in the catalog (film table)
-- but have NO physical copies in store inventory (inventory table).
-- Key Concept: LEFT JOIN + WHERE right_table.id IS NULL 
-- isolates unmatched records.
-- ========================================================
SELECT 
    f.film_id AS Film_ID, 
    f.title AS Title,
    i.inventory_id AS Inventory_ID
FROM film f
LEFT JOIN inventory i ON f.film_id = i.film_id
WHERE i.inventory_id IS NULL;


-- ========================================================
-- Query 4: LEFT JOIN with Aggregations (COUNT + GROUP BY)
-- Purpose: Count how many films belong to EVERY category.
-- Key Concept: COUNT(fc.film_id) counts non-NULL values, 
-- returning 0 for categories with no films.
-- ========================================================
SELECT 
    c.name AS Category_Name, 
    COUNT(fc.film_id) AS Total_Films
FROM category c
LEFT JOIN film_category fc ON c.category_id = fc.category_id
GROUP BY c.category_id, c.name;


-- ========================================================
-- Query 5: Multi-Table LEFT JOIN (3 Tables)
-- Purpose: Join Film -> Inventory -> Rental.
-- Key Concept: Chain multiple LEFT JOINs to inspect relationships 
-- across catalog items, physical stock, and customer rentals.
-- ========================================================
SELECT 
    f.title AS Title, 
    i.inventory_id AS Inventory_ID, 
    r.rental_date AS Rental_Date
FROM film f
LEFT JOIN inventory i ON f.film_id = i.film_id
LEFT JOIN rental r ON i.inventory_id = r.inventory_id
WHERE r.rental_date IS NULL;

-- ========================================================
-- Query 6: LEFT JOIN with COALESCE and SUM() Aggregation
-- Purpose: Calculate total payments per customer, ensuring customers 
-- with zero payments are included and displayed with 0.
-- Key Concept: COALESCE(..., 0) converts NULL sums into 0, and 
-- GROUP BY aggregates payments per unique customer.
-- ========================================================
SELECT 
    c.first_name AS FIRST_NAME, 
    c.last_name AS LAST_NAME,
    COALESCE(SUM(p.amount), 0) AS TOTAL_AMOUNT
FROM customer c
LEFT JOIN payment p ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name;


-- ========================================================
-- Query 7: Filtering in the ON Clause vs WHERE Clause
-- Purpose: Count rentals in 2005 per customer, ensuring customers 
-- with zero rentals in 2005 still appear with a count of 0.
-- Key Concept: Placing the date filter inside the ON clause 
-- preserves unmatched left rows (returning 0), whereas WHERE turns 
-- the LEFT JOIN into an INNER JOIN by filtering out NULLs.
-- ========================================================
SELECT 
    c.first_name AS FIRST_NAME, 
    c.last_name AS LAST_NAME,
    COUNT(r.rental_id) AS RENTALS_IN_2005
FROM customer c
LEFT JOIN rental r ON c.customer_id = r.customer_id 
    AND YEAR(r.rental_date) = 2005
GROUP BY c.customer_id, c.first_name, c.last_name;

-- ========================================================
-- Level 1: Basic Left Join (Store Managers)
-- Purpose: List every store and its managing staff member.
-- Key Concept: Using LEFT JOIN to ensure all stores appear, 
-- joining store manager ID to staff ID.
-- ========================================================
SELECT 
    st.store_id AS STORE_ID, 
    sf.first_name AS FIRST_NAME,
    sf.last_name AS LAST_NAME
FROM store st
LEFT JOIN staff sf ON st.manager_staff_id = sf.staff_id;

-- ========================================================
-- Query 8 (Level 1): Multi-Table LEFT JOIN (Film -> Inventory -> Rental)
-- Purpose: Track rental activity dates for every film title, including 
-- catalog items that have never been rented or inventory records.
-- Key Concept: Sequential LEFT JOINs across 3 tables retain all left 
-- rows even when downstream references are NULL.
-- ========================================================
SELECT 
    f.title       AS Title, 
    r.rental_date AS Rental_Date
FROM film f
LEFT JOIN inventory i ON f.film_id = i.film_id
LEFT JOIN rental r    ON i.inventory_id = r.inventory_id;


-- ========================================================
-- Query 9 (Level 2): Customers Without Rentals
-- Purpose: Identify registered customers who have zero rental records.
-- Key Concept: LEFT JOIN combined with WHERE right_table.id IS NULL 
-- filters exclusively for unmatched rows.
-- ========================================================
SELECT 
    c.customer_id AS Customer_ID, 
    c.first_name  AS First_Name,
    c.last_name   AS Last_Name
FROM customer c
LEFT JOIN rental r ON c.customer_id = r.customer_id
WHERE r.rental_id IS NULL;


-- ========================================================
-- Query 10 (Level 3): Rental Count Per Staff Member
-- Purpose: Calculate total rentals processed per staff member, ensuring 
-- staff with zero rentals are included.
-- Key Concept: LEFT JOIN + COUNT(r.rental_id) + GROUP BY aggregates 
-- counts correctly while preserving staff records with 0 rentals.
-- ========================================================
SELECT 
    s.staff_id          AS Staff_ID, 
    s.first_name        AS First_Name,
    s.last_name         AS Last_Name, 
    COUNT(r.rental_id)  AS Total_Rentals
FROM staff s
LEFT JOIN rental r ON s.staff_id = r.staff_id
GROUP BY s.staff_id, s.first_name, s.last_name;
