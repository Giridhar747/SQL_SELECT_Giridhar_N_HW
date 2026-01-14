/* 
   PART 1 – TASK 1
   TASK CONDITIONS:
   Show all the animation movies released between 2017 and 2019
   with rental rate greater than 1, sorted alphabetically.

   BUSINESS LOGIC INTERPRETATION:
   The marketing team wants to promote recent animation movies
   that are family-friendly and priced above than the minimum rate.
  */


-- JOIN SOLUTION

SELECT
    f.title,
    f.release_year,
    f.rental_rate
FROM public.film AS f
INNER JOIN public.film_category AS fc
    ON f.film_id = fc.film_id
INNER JOIN public.category AS c
    ON fc.category_id = c.category_id
WHERE c.name = 'Animation'
  AND f.release_year BETWEEN 2017 AND 2019
  AND f.rental_rate > 1
ORDER BY f.title;

-- Advantages (JOIN):
-- • Best performance and scalability
-- • Clear table relationships
-- • Suitable for production systems
-- Disadvantages (JOIN):
-- • Slightly verbose for beginners



-- SUBQUERY SOLUTION

SELECT
    f.title,
    f.release_year,
    f.rental_rate
FROM public.film AS f
WHERE f.film_id IN (
    SELECT fc.film_id
    FROM public.film_category AS fc
    INNER JOIN public.category AS c
        ON fc.category_id = c.category_id
    WHERE c.name = 'Animation'
)
AND f.release_year BETWEEN 2017 AND 2019
AND f.rental_rate > 1
ORDER BY f.title;

-- Advantages (Subquery):
-- • Simple and intuitive structure
-- • Easy to understand for beginners
-- Disadvantages (Subquery):
-- • Slower performance on the large datasets
-- • Harder to optimize



-- CTE SOLUTION

WITH animation_movies AS (
    SELECT
        f.film_id,
        f.title,
        f.release_year,
        f.rental_rate
    FROM public.film AS f
    INNER JOIN public.film_category AS fc
        ON f.film_id = fc.film_id
    INNER JOIN public.category AS c
        ON fc.category_id = c.category_id
    WHERE c.name = 'Animation'
)
SELECT
    title,
    release_year,
    rental_rate
FROM animation_movies
WHERE release_year BETWEEN 2017 AND 2019
  AND rental_rate > 1
ORDER BY title;

-- Advantages (CTE):
-- • Best readability and explanation
-- • Easy to debug and maintain
-- Disadvantages (CTE):
-- • May use more memory in the complex queries



/* 
   PART 1 – TASK 2
   TASK CONDITIONS:
   Calculate revenue earned by each store after March 2017.
   Address and address2 should be shown in the single column.

   BUSINESS LOGIC INTERPRETATION:
   Finance wants a post-Q1 revenue data to the evaluate store
   performance and profitability.
   */


-- JOIN SOLUTION

SELECT
    CONCAT(a.address, ' ', COALESCE(a.address2, '')) AS store_address,
    SUM(p.amount) AS total_revenue
FROM public.payment AS p
INNER JOIN public.staff AS s
    ON p.staff_id = s.staff_id
INNER JOIN public.store AS st
    ON s.store_id = st.store_id
INNER JOIN public.address AS a
    ON st.address_id = a.address_id
WHERE p.payment_date >= DATE '2017-04-01'
GROUP BY a.address, a.address2
ORDER BY total_revenue DESC;

-- Advantages (JOIN):
-- • Fastest execution
-- • Suitable for financial reporting
-- Disadvantages (JOIN):
-- • Longer query length


-- SUBQUERY SOLUTION

SELECT
    store_address,
    SUM(amount) AS total_revenue
FROM (
    SELECT
        CONCAT(a.address, ' ', COALESCE(a.address2, '')) AS store_address,
        p.amount
    FROM public.payment AS p
    INNER JOIN public.staff AS s ON p.staff_id = s.staff_id
    INNER JOIN public.store AS st ON s.store_id = st.store_id
    INNER JOIN public.address AS a ON st.address_id = a.address_id
    WHERE p.payment_date >= DATE '2017-04-01'
) AS store_data
GROUP BY store_address;

-- Advantages (Subquery):
-- • Clear separation of logic
-- Disadvantages (Subquery):
-- • Nested queries will reduce the readability



-- CTE SOLUTION

WITH store_payments AS (
    SELECT
        CONCAT(a.address, ' ', COALESCE(a.address2, '')) AS store_address,
        p.amount
    FROM public.payment AS p
    INNER JOIN public.staff AS s ON p.staff_id = s.staff_id
    INNER JOIN public.store AS st ON s.store_id = st.store_id
    INNER JOIN public.address AS a ON st.address_id = a.address_id
    WHERE p.payment_date >= DATE '2017-04-01'
)
SELECT
    store_address,
    SUM(amount) AS total_revenue
FROM store_payments
GROUP BY store_address;

-- Advantages (CTE):
-- • Very readable and explainable
-- Disadvantages (CTE):
-- • Slightly more complex for the simple aggregations



/* 
   PART 1 – TASK 3
   TASK CONDITIONS:
   Show top 5 actors by number of movies released after 2015.

   BUSINESS LOGIC INTERPRETATION:
   Marketing wants to focus promotions on actors with
   strong recent industry activity.
    */


-- JOIN SOLUTION

SELECT
    a.first_name,
    a.last_name,
    COUNT(fa.film_id) AS number_of_movies
FROM public.actor AS a
INNER JOIN public.film_actor AS fa
    ON a.actor_id = fa.actor_id
INNER JOIN public.film AS f
    ON fa.film_id = f.film_id
WHERE f.release_year > 2015
GROUP BY a.first_name, a.last_name
ORDER BY number_of_movies DESC
LIMIT 5;

-- Advantages (JOIN):
-- • Efficient counting
-- • Clear relationships
-- Disadvantages (JOIN):
-- • Requires understanding joins



-- SUBQUERY SOLUTION

SELECT *
FROM (
    SELECT
        a.first_name,
        a.last_name,
        COUNT(fa.film_id) AS number_of_movies
    FROM public.actor AS a
    INNER JOIN public.film_actor AS fa ON a.actor_id = fa.actor_id
    INNER JOIN public.film AS f ON fa.film_id = f.film_id
    WHERE f.release_year > 2015
    GROUP BY a.first_name, a.last_name
) AS actor_movies
ORDER BY number_of_movies DESC
LIMIT 5;

-- Advantages (Subquery):
-- • Easy to read step-by-step
-- Disadvantages (Subquery):
-- • Extra nesting



-- CTE SOLUTION

WITH actor_counts AS (
    SELECT
        a.first_name,
        a.last_name,
        COUNT(fa.film_id) AS number_of_movies
    FROM public.actor AS a
    INNER JOIN public.film_actor AS fa ON a.actor_id = fa.actor_id
    INNER JOIN public.film AS f ON fa.film_id = f.film_id
    WHERE f.release_year > 2015
    GROUP BY a.first_name, a.last_name
)
SELECT *
FROM actor_counts
ORDER BY number_of_movies DESC
LIMIT 5;

-- Advantages (CTE):
-- • Best for the explanation and debugging purposes
-- Disadvantages (CTE):
-- • Slight performance overhead



/* 
   PART 1 – TASK 4
   TASK CONDITIONS:
   Show number of Drama, Travel, and Documentary movies per year.

   BUSINESS LOGIC INTERPRETATION:
   Marketing wants to understand yearly genre production trends
   to plan genre-specific campaigns.
    */


-- JOIN SOLUTION

SELECT
    f.release_year,
    SUM(CASE WHEN c.name = 'Drama' THEN 1 ELSE 0 END) AS number_of_drama_movies,
    SUM(CASE WHEN c.name = 'Travel' THEN 1 ELSE 0 END) AS number_of_travel_movies,
    SUM(CASE WHEN c.name = 'Documentary' THEN 1 ELSE 0 END) AS number_of_documentary_movies
FROM public.film AS f
LEFT JOIN public.film_category AS fc
    ON f.film_id = fc.film_id
LEFT JOIN public.category AS c
    ON fc.category_id = c.category_id
GROUP BY f.release_year
ORDER BY f.release_year DESC;

-- Advantages (JOIN):
-- • Accurate aggregation
-- • Handles NULL values properly
-- Disadvantages (JOIN):
-- • Slightly complex CASE logic



-- SUBQUERY SOLUTION

SELECT
    release_year,
    SUM(drama_flag) AS number_of_drama_movies,
    SUM(travel_flag) AS number_of_travel_movies,
    SUM(doc_flag) AS number_of_documentary_movies
FROM (
    SELECT
        f.release_year,
        CASE WHEN c.name = 'Drama' THEN 1 ELSE 0 END AS drama_flag,
        CASE WHEN c.name = 'Travel' THEN 1 ELSE 0 END AS travel_flag,
        CASE WHEN c.name = 'Documentary' THEN 1 ELSE 0 END AS doc_flag
    FROM public.film AS f
    LEFT JOIN public.film_category AS fc ON f.film_id = fc.film_id
    LEFT JOIN public.category AS c ON fc.category_id = c.category_id
) AS genre_data
GROUP BY release_year
ORDER BY release_year DESC;

-- Advantages (Subquery):
-- • Clear separation of logic
-- Disadvantages (Subquery):
-- • More verbose



-- CTE SOLUTION

WITH yearly_genres AS (
    SELECT
        f.release_year,
        CASE WHEN c.name = 'Drama' THEN 1 ELSE 0 END AS drama_flag,
        CASE WHEN c.name = 'Travel' THEN 1 ELSE 0 END AS travel_flag,
        CASE WHEN c.name = 'Documentary' THEN 1 ELSE 0 END AS doc_flag
    FROM public.film AS f
    LEFT JOIN public.film_category AS fc ON f.film_id = fc.film_id
    LEFT JOIN public.category AS c ON fc.category_id = c.category_id
)
SELECT
    release_year,
    SUM(drama_flag) AS number_of_drama_movies,
    SUM(travel_flag) AS number_of_travel_movies,
    SUM(doc_flag) AS number_of_documentary_movies
FROM yearly_genres
GROUP BY release_year
ORDER BY release_year DESC;

-- Advantages (CTE):
-- • Most readable and maintainable
-- Disadvantages (CTE):
-- • Slight complex for the simple reports

