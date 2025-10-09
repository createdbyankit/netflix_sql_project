-- Netflix Project

-- DROP TABLE IF EXISTS netflix;

CREATE TABLE netflix(
	show_id VARCHAR(6),
	type VARCHAR(10),
	title VARCHAR(150),
	director VARCHAR(250),
	casts VARCHAR(1000),
	country VARCHAR(150),
	date_added VARCHAR(50),
	release_year INT,
	rating VARCHAR(15),
	duration VARCHAR(15),
	listed_in VARCHAR(100),
	description VARCHAR(250) 
	);	

SELECT * 
FROM netflix;

SELECT 
	COUNT(*) as total_content
FROM netflix;

SELECT
	DISTINCT type as content_type
FROM netflix;

SELECT *
FROM netflix;


-- 15 Business Problems & Solutions

/* 
01. Count the number of Movies vs TV Shows
02. Find the most common rating for movies and TV shows
03. List all movies released in a specific year (e.g., 2020)
04. Find the top 5 countries with the most content on Netflix
05. Identify the longest movie
06. Find content added in the last 5 years
07. Find all the movies/TV shows by director 'Rajiv Chilaka'!
08. List all TV shows with more than 5 seasons
09. Count the number of content items in each genre
10. Find each year and the average numbers of content release in India on netflix. 
	return top 5 year with highest avg content release!
11. List all movies that are documentaries
12. Find all content without a director
13. Find how many movies actor 'Salman Khan' appeared in last 10 years!
14. Find the top 10 actors who have appeared in the highest number of movies produced in India.
15. Categorize the content based on the presence of the keywords 'kill' and 'violence' in 
	the description field. Label content containing these keywords as 'Bad' and all other 
	content as 'Good'. Count how many items fall into each category. 
*/


-- Q1. Count the number of Movies vs TV Shows

SELECT 
	type, 
	COUNT(*) toal_content
FROM netflix
GROUP BY 1;


-- Q2. Find the most common rating for movies and TV shows

SELECT
	type,
	rating
FROM
	(
	SELECT 
		type,
		rating, 
		count(*),
		RANK() OVER(PARTITION BY type ORDER BY COUNT(*) DESC) as ranking
	FROM netflix
	GROUP BY 1, 2
	ORDER BY 1, 3 DESC
	) t1
WHERE
	ranking = 1;


-- Q3. List all movies released in a specific year (e.g., 2020)

SELECT *
FROM netflix
WHERE
	type = 'Movie' AND
	release_year = 2020;


-- Q4. Find the top 5 countries with the most content on Netflix

SELECT
	UNNEST(STRING_TO_ARRAY(country, ',')) as new_country,
	COUNT(show_id) as total_content
FROM netflix
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;


-- Q5. Identify the longest movie

SELECT * FROM netflix

SELECT *
FROM netflix
WHERE
	type = 'Movie'
	AND
	duration = (SELECT MAX(duration) FROM netflix);


-- Q6. Find content added in the last 5 years

SELECT  *
FROM netflix
WHERE
    TO_DATE(date_added, 'FMMonth DD, YYYY') >=
    CURRENT_DATE - INTERVAL '5 years';


-- Q7. Find all the movies/TV shows by director 'Rajiv Chilaka'!

SELECT *
FROM netflix
WHERE
	director ILIKE '%Rajiv Chilaka%';


-- Q8. List all TV shows with more than 5 seasons

SElECT *
FROM netflix
WHERE
	type = 'TV Show'
	AND
	SPLIT_PART(duration, ' ', 1)::numeric > 5;


-- Q9. Count the number of content items in each genre

SELECT
	UNNEST(STRING_TO_ARRAY(listed_in, ',')) genre,
	COUNT(show_id) toal_content
FROM netflix
GROUP BY 1;


-- Q10. Find each year and the average numbers of content release in India on netflix. 
--	return top 5 year with highest avg content release!

SELECT
	EXTRACT(YEAR FROM TO_DATE(date_added, 'Month DD, YYYY')) AS Year,
	COUNT(*) yearly_content,
	ROUND(
	COUNT(*)::numeric/(SELECT COUNT(*) FROM netflix WHERE country = 'India')::numeric * 100
	,2) avg_content_per_year
FROM netflix
WHERE country = 'India'
GROUP BY 1;


-- Q11. List all movies that are documentaries

SELECT *
FROM netflix
WHERE listed_in ILike '%Documentaries%';


-- Q12. Find all content without a director

SELECT * 
FROM netflix
WHERE director IS NULL;


-- Q13. Find how many movies actor 'Salman Khan' appeared in last 10 years!

SELECT *
FROM netflix
WHERE casts ILIKE '%salman khan%' 
	AND release_year > EXTRACT(YEAR FROM CURRENT_DATE) - 10


-- Q14. Find the top 10 actors who have appeared in the highest number of movies produced in India.

SELECT 
	UNNEST(STRING_TO_ARRAY(casts, ',')) actors,
	COUNT(*) as total_content
FROM netflix
WHERE country ILIKE '%india'
GROUP BY 1
ORDER BY 2 DESC
LIMIT 10


-- Q15. Categorize the content based on the presence of the keywords 'kill' and 'violence' in the description field.
--  Label content containing these keywords as 'Bad' and all other content as 'Good'. Count how many items fall into each category.

WITH new_table
AS
(SELECT *,
	CASE 
	WHEN description ILIKE '%kill%' OR
	description ILIKE '%violence%' THEN 'Bad Content'
	ELSE 'Good Contetnt'
	END AS category
FROM netflix)

SELECT category,
	COUNT(*) total_content
FROM new_table
GROUP BY 1;
	