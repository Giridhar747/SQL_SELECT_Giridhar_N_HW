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

/* 
   PART 2 – TASK 1
   TASK CONDITIONS:
   Show three employees who generated the highest revenue
   during the year 2017.

   BUSINESS LOGIC INTERPRETATION:
   The HR team wants to identify top-performing employees
   based on the total payment amounts they processed in 2017
   in order to reward high contributors.
   */


-- JOIN SOLUTION

SELECT
    s.staff_id,
    s.first_name,
    s.last_name,
    s.store_id,
    SUM(p.amount) AS total_revenue
FROM public.payment AS p
INNER JOIN public.staff AS s
    ON p.staff_id = s.staff_id
WHERE p.payment_date >= DATE '2017-01-01'
  AND p.payment_date <= DATE '2017-12-31'
GROUP BY
    s.staff_id,
    s.first_name,
    s.last_name,
    s.store_id
ORDER BY total_revenue DESC
LIMIT 3;

-- Advantages (JOIN):
-- • Faster execution using direct table relationships
-- • Accurate aggregation of employee revenue
-- • Easy to justify during the business review
-- Disadvantages (JOIN):
-- • Requires understanding of  the joins and grouping 



-- SUBQUERY SOLUTION

SELECT
    staff_id,
    first_name,
    last_name,
    store_id,
    total_revenue
FROM (
    SELECT
        s.staff_id,
        s.first_name,
        s.last_name,
        s.store_id,
        SUM(p.amount) AS total_revenue
    FROM public.payment AS p
    INNER JOIN public.staff AS s
        ON p.staff_id = s.staff_id
    WHERE p.payment_date >= DATE '2017-01-01'
      AND p.payment_date <= DATE '2017-12-31'
    GROUP BY
        s.staff_id,
        s.first_name,
        s.last_name,
        s.store_id
) AS staff_revenue
ORDER BY total_revenue DESC
LIMIT 3;

-- Advantages (Subquery):
-- • Step-by-step logic is easy to follow
-- Disadvantages (Subquery):
-- • Nested structure may reduce readability
-- • Less efficient on the very large datasets



-- CTE SOLUTION

WITH staff_revenue AS (
    SELECT
        s.staff_id,
        s.first_name,
        s.last_name,
        s.store_id,
        SUM(p.amount) AS total_revenue
    FROM public.payment AS p
    INNER JOIN public.staff AS s
        ON p.staff_id = s.staff_id
    WHERE p.payment_date >= DATE '2017-01-01'
      AND p.payment_date <= DATE '2017-12-31'
    GROUP BY
        s.staff_id,
        s.first_name,
        s.last_name,
        s.store_id
)
SELECT
    staff_id,
    first_name,
    last_name,
    store_id,
    total_revenue
FROM staff_revenue
ORDER BY total_revenue DESC
LIMIT 3;

-- Advantages (CTE):
-- • Best readability and explanation
-- • Easy to debug and maintain
-- Disadvantages (CTE):
-- • Slightly complex for small datasets



/* 
   PART 2 – TASK 2
   TASK CONDITIONS:
   Show the five most rented movies and their expected
   audience age group based on movie ratings.

   BUSINESS LOGIC INTERPRETATION:
   The marketing team uses movie ratings to estimate
   suitable audience age groups for popular films.
 */


-- JOIN SOLUTION

SELECT
    f.title,
    COUNT(r.rental_id) AS number_of_rentals,
    CASE
        WHEN f.rating = 'G' THEN 'All ages'
        WHEN f.rating = 'PG' THEN '8+'
        WHEN f.rating = 'PG-13' THEN '13+'
        WHEN f.rating = 'R' THEN '17+'
        ELSE '18+'
    END AS expected_age_group
FROM public.film AS f
INNER JOIN public.inventory AS i
    ON f.film_id = i.film_id
INNER JOIN public.rental AS r
    ON i.inventory_id = r.inventory_id
GROUP BY
    f.title,
    f.rating
ORDER BY number_of_rentals DESC
LIMIT 5;

-- Advantages (JOIN):
-- • Accurate rental counting
-- • Clear data relationships
-- Disadvantages (JOIN):
-- • CASE logic may slightly increases complexity



/* 
   PART 3 – V1
   TASK CONDITIONS:
   Find actors with the longest inactivity period.

   BUSINESS LOGIC INTERPRETATION:
   This helps understand which actors have not appeared
   in recent films by comparing their last release year
   with the current year.
 */

-- JOIN SOLUTION

SELECT
    a.first_name,
    a.last_name,
    EXTRACT(YEAR FROM CURRENT_DATE) - MAX(f.release_year) AS inactivity_years
FROM public.actor AS a
INNER JOIN public.film_actor AS fa
    ON a.actor_id = fa.actor_id
INNER JOIN public.film AS f
    ON fa.film_id = f.film_id
GROUP BY
    a.first_name,
    a.last_name
ORDER BY inactivity_years DESC;

-- Advantages:
-- • Simple and effective calculation
-- • Uses existing schema attributes
-- Disadvantages:
-- • Assumes release_year reflects the actual activity



/* 
   PART 3 – V2
   TASK CONDITIONS:
   Identify year gaps between movies for each actor.

   BUSINESS LOGIC INTERPRETATION:
   This query will highlights breaks or slow periods in an
   actor’s career by comparing the release years.
  */

-- CTE SOLUTION

WITH actor_movies AS (
    SELECT
        a.actor_id,
        a.first_name,
        a.last_name,
        f.release_year
    FROM public.actor AS a
    INNER JOIN public.film_actor AS fa
        ON a.actor_id = fa.actor_id
    INNER JOIN public.film AS f
        ON fa.film_id = f.film_id
)
SELECT
    m1.first_name,
    m1.last_name,
    m2.release_year - m1.release_year AS gap_years
FROM actor_movies AS m1
INNER JOIN actor_movies AS m2
    ON m1.actor_id = m2.actor_id
   AND m2.release_year > m1.release_year
ORDER BY gap_years DESC;

-- Advantages (CTE):
-- • Clear separation of logic
-- • Easy to explain during review
-- Disadvantages (CTE):
-- • it will Compares the all possible combinations, not only consecutive years


