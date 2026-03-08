---------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------
------MOVIE INDUSTRY ANAYTICS PROJECT
------Dataset: IMDb Movies (2000 -2025) M0vies enriched 5K 
------Tool: PostgreSQL
----------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------


drop table if exists movie_insights;
-----------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------
--Table Creation
-----------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------
create table movie_insights (
    imdb_id VARCHAR(10) PRIMARY KEY,
    title TEXT NOT NULL,
    original_title TEXT,
    is_adult BOOLEAN DEFAULT FALSE,
    release_year INTEGER,
    runtime_minutes INTEGER,
    genres TEXT,
    avg_rating NUMERIC(3,1),
    total_votes INTEGER,
    director TEXT,
    writer TEXT,
    actors TEXT,
    plot_summary TEXT,
    budget BIGINT,
    revenue BIGINT,
    popularity_score NUMERIC,
    tagline TEXT,
    tmdb_id INTEGER,
    country TEXT,
    languages TEXT,
    poster_url TEXT
);

----------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------
--DATA EXPLORATION
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
--count of row
SELECT COUNT(*) FROM movie_insights;

--sample data
SELECT * FROM movie_insights
LIMIT 10;

--null values
SELECT * FROM movie_insights
WHERE imdb_id IS NULL
OR
title IS NULL
OR
original_title IS NULL
OR
is_adult IS NULL
OR
release_year IS NULL
OR
runtime_minutes IS NULL
OR
genres IS NULL
OR
avg_rating IS NULL
OR
total_votes IS NULL
OR 
director IS NULL
OR
writer IS NULL
OR
actors IS NULL
OR
plot_summary IS NULL
OR
budget IS NULL
OR
revenue IS NULL
OR
popularity_score IS NULL
OR
tagline IS NULL
OR 
tmdb_id IS NULL
OR
country IS NULL
OR
languages IS NULL
OR
poster_url IS NULL;

--Updates
UPDATE movie_insights
SET runtime_minutes = 0
WHERE runtime_minutes IS NULL;

UPDATE movie_insights
SET tmdb_id = 0
WHERE tmdb_id IS NULL;

UPDATE movie_insights
SET writer = 'Unknown'
WHERE writer IS NULL;

UPDATE movie_insights
SET poster_url = 'NA'
WHERE poster_url IS NULL;

UPDATE movie_insights
SET actors = 'Unknown'
WHERE actors IS NULL;

UPDATE movie_insights
SET tagline = 'NA'
WHERE tagline IS NULL;

UPDATE movie_insights
SET plot_summary = 'NA'
WHERE plot_summary IS NULL;

UPDATE movie_insights
SET languages = 'Malayalam'
WHERE languages IS NULL;

----------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------
--GENRE TREND ANALYSIS
----------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------
--different genres
SELECT DISTINCT genres
FROM movie_insights
ORDER BY genres;

--movies per year
SELECT release_year, COUNT(*) AS total_movies
FROM movie_insights
GROUP BY release_year
ORDER BY release_year;

SELECT genres, COUNT(*) AS movie_count
FROM movie_insights
GROUP BY genres
ORDER BY movie_count DESC
LIMIT 10;

-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
--RATING ANALYSIS
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
SELECT title, avg_rating, total_votes
FROM movie_insights
ORDER BY avg_rating DESC
LIMIT 10;

--Rating by avoiding low vote bias
SELECT title, avg_rating, total_votes
FROM movie_insights
WHERE total_votes > 50000
ORDER BY avg_rating DESC
LIMIT 10;

-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
--DIRECTOR PERFORMANCE ANALYSIS
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
SELECT director,
COUNT(*) AS total_movies,
AVG(avg_rating) AS average_rating
FROM movie_insights
WHERE director IS NOT NULL
GROUP BY director
HAVING COUNT(*) >= 3
ORDER BY average_rating DESC
LIMIT 10;

-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
--FINANCIAL ANALYSIS (BUDGET VS REVENUE)
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
SELECT title,
budget,
revenue,
(revenue - budget) AS profit
FROM movie_insights
WHERE budget > 0
ORDER BY profit DESC
LIMIT 10;

-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
--RETURN ON INVESTMENT ANALYSIS
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
SELECT title,
budget,
revenue,
ROUND((revenue - budget) / budget,2) AS roi
FROM movie_insights
WHERE budget > 0
ORDER BY roi DESC
LIMIT 10;

-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
--POPULARITY VS RATING
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
SELECT
ROUND(avg_rating,1) AS rating_group,
AVG(popularity_score) AS avg_popularity,
COUNT(*) AS movie_count
FROM movie_insights
GROUP BY rating_group
ORDER BY rating_group DESC;

-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
--COUNTRY BASED MOVIE PRODUCTION
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
SELECT country, COUNT(*) AS total_movies
FROM movie_insights
GROUP BY country
ORDER BY total_movies DESC
LIMIT 10;

-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
--RUNTIME TREND
-----------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
SELECT
CASE
WHEN runtime_minutes < 90 THEN 'Short Film'
WHEN runtime_minutes BETWEEN 90 AND 120 THEN 'Standard'
ELSE 'Long Film'
END AS runtime_category,
COUNT(*) AS movie_count
FROM movie_insights
GROUP BY runtime_category;

-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
--ACTOR APPEARANCE ANALYSIS
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
SELECT actors,
COUNT(*) AS movie_count
FROM movie_insights
WHERE actors <> 'Unknown'
GROUP BY actors
ORDER BY movie_count DESC
LIMIT 10;
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
--TREND OVER TIME
------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
SELECT release_year,
AVG(avg_rating) AS average_rating
FROM movie_insights
GROUP BY release_year
ORDER BY release_year;

------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
--RANKING MOVIES WITHIN EACH YEAR
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
SELECT
    release_year,
    title,
    avg_rating,
    total_votes,
    RANK() OVER (
        PARTITION BY release_year
        ORDER BY avg_rating DESC
    ) AS yearly_rank
FROM movie_insights
WHERE total_votes > 50000;

-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
--WITH THAT OF TOP 5 MOVIES
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
WITH ranked_movies AS (
    SELECT
        release_year,
        title,
        avg_rating,
        total_votes,
        RANK() OVER (
            PARTITION BY release_year
            ORDER BY avg_rating DESC
        ) AS rank_position
    FROM movie_insights
    WHERE total_votes > 50000
)
SELECT *
FROM ranked_movies
WHERE rank_position <= 5
ORDER BY release_year DESC;
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
--DIRECTOR SUCCESS RANKING
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
WITH director_stats AS (
    SELECT
        director,
        COUNT(*) AS total_movies,
        AVG(avg_rating) AS average_rating
    FROM movie_insights
    WHERE director IS NOT NULL
    GROUP BY director
)

SELECT
    director,
    total_movies,
    average_rating,
    DENSE_RANK() OVER (
        ORDER BY average_rating DESC
    ) AS director_rank
FROM director_stats
WHERE total_movies >= 3
ORDER BY director_rank
LIMIT 10;

-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
--PROFITABILITY LEADERBOARD
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
WITH roi_calc AS (
    SELECT
        title,
        budget,
        revenue,
        (revenue - budget) AS profit,
        ROUND((revenue - budget) / budget,2) AS roi
    FROM movie_insights
    WHERE budget > 0
)

SELECT
    title,
    budget,
    revenue,
    profit,
    roi,
    RANK() OVER (
        ORDER BY roi DESC
    ) AS roi_rank
FROM roi_calc
LIMIT 10;

----------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------
--RUNNING TREND OF MOVIE RATINGS OVER TIME
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
SELECT
    release_year,
    AVG(avg_rating) AS yearly_avg_rating,
    ROUND(
        AVG(AVG(avg_rating)) OVER (
            ORDER BY release_year
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),2
    ) AS moving_avg_rating
FROM movie_insights
GROUP BY release_year
ORDER BY release_year;

-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
--MOST PRODUCTIVE ACTORS
------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
WITH actor_counts AS (
    SELECT
        actors,
        COUNT(*) AS movie_count,
        AVG(avg_rating) AS average_rating
    FROM movie_insights
    WHERE actors <> 'Unknown'
    GROUP BY actors
)
SELECT
    actors,
    movie_count,
    average_rating,
    DENSE_RANK() OVER (
        ORDER BY movie_count DESC
    ) AS actor_rank
FROM actor_counts
LIMIT 50;

________________________________________________________________________________________________
_______________________________________________________________________________________________
--REVENUE VS RATING PERFORMANCE QUADRANT
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------

SELECT
    title,
	avg_rating,
	revenue,
	NTILE(4) OVER (ORDER BY revenue DESC) AS revenue_quartile
	FROM movie_insights
	Where revenue IS NOT NULL;