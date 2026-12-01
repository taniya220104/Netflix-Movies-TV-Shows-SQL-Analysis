SELECT *
FROM netflix;

SELECT 
	COUNT(*) AS total_count
FROM netflix;

SELECT DISTINCT type
FROM netflix;

---15 Business Problems
--1. Count the number of Movies vs Tv Shows
SELECT 
	type,
	COUNT(*) as total_content
FROM netflix
GROUP BY type;
--2. Find the most common rating for Movies and Tv Shows
SELECT type, rating
FROM
(
SELECT 
	type,
	rating,
	COUNT(*) AS rating_count,
	DENSE_RANK()OVER(
PARTITION BY type
ORDER BY COUNT(*) DESC ) AS ranking
FROM netflix
GROUP BY type, rating
ORDER BY type,rating_count DESC
)
WHERE ranking = 1;

-- 3. List all Movies released in a specific year (e.g., 2020)
SELECT type, title,release_year
FROM netflix
WHERE type = 'Movie'
AND release_year = 2020;

--4.Find top 5 countries with the most content on Netflix

SELECT UNNEST(STRING_TO_ARRAY(country,',')) AS new_country,
COUNT(show_id) as total_content
FROM netflix
GROUP BY new_country
ORDER BY COUNT(show_id) DESC
LIMIT 5;

---5.Identify the longest movie
SELECT type,title, duration
FROM netflix
WHERE type = 'Movie'
AND duration = (SELECT MAX(duration)
FROM netflix);

--6.Find the content added in last 5 years
SELECT *
FROM netflix
WHERE TO_DATE(TRIM(date_added), 'Month DD, YYYY') >= (
    SELECT MAX(TO_DATE(TRIM(date_added), 'Month DD, YYYY')) - INTERVAL '5 years'
    FROM netflix
);

--7. Find all the Movies/ TV Shows by director 'Rajiv Chilaka'
SELECT type, title, director
FROM netflix
WHERE director LIKE '%Rajiv Chilaka%';

--8. List all TV Shows with more than 5 seasons
SELECT title, duration
FROM netflix
WHERE type = 'TV Show'
AND
SPLIT_PART(duration,' ',1):: INT> 5  ;

--9. Count the number of content items in each genre
SELECT UNNEST(STRING_TO_ARRAY(listed_in,','))AS genre,
COUNT(show_id) AS total_content
FROM netflix
GROUP BY UNNEST(STRING_TO_ARRAY(listed_in,','));

--10.Find each year and the average number of content release by India on Netflix.
--return top 5 year with highest avg content release!
SELECT 
EXTRACT(YEAR FROM TO_DATE(TRIM(date_added), 'Month DD, YYYY')) AS release_year,
COUNT(*) AS total_release,
ROUND(COUNT(*)::NUMERIC / (SELECT COUNT(*) FROM netflix
WHERE country ILIKE '%India%')::NUMERIC * 100, 2) AS avg_release_pct
FROM netflix
WHERE country ILIKE '%India%'
  AND date_added IS NOT NULL
GROUP BY 1
ORDER BY avg_release_pct DESC
LIMIT 5;

--11. List all the Movies that are documentries
SELECT *
FROM netflix
WHERE type = 'Movie'
  AND listed_in ILIKE '%Documentaries%';


--12.Find all the content without a director
SELECT *
FROM netflix
WHERE director IS NULL;

--13. Find how many movies actor 'Salman Khan' appeared in last 10 years
SELECT *
FROM netflix
WHERE casts ILIKE '%Salman Khan%'
  AND type = 'Movie'
  AND release_year >= (SELECT MAX(release_year) FROM netflix) - 10;

--14. Find the top 10 actors who have appeared in the highest number of movies produced in India
SELECT 
    TRIM(UNNEST(STRING_TO_ARRAY(casts, ','))) AS actor,
    COUNT(*) AS total_movies
FROM netflix
WHERE type = 'Movie'
  AND country ILIKE '%India%'
GROUP BY actor
ORDER BY total_movies DESC
LIMIT 10;

--15. Categorize the content based on the presence of the keyword 'Kill'
--and 'violence'in the description field. Label content containing these keywords as 'Bad'
--and all other content as 'Good'. Count how many items fall into each category.

SELECT 
    CASE 
        WHEN description ILIKE '%kill%' OR description ILIKE '%violence%' THEN 'Bad'
        ELSE 'Good'
    END AS category,
    COUNT(*) AS total_content
FROM netflix
GROUP BY category;
