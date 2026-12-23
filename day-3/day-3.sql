-- Create database movie_db
CREATE DATABASE movie_db;

-- Create a movies table
CREATE TABLE movies (
  movie_id SERIAL PRIMARY KEY,
  title VARCHAR(200) NOT NULL,
  release_date INTEGER
);

-- Add a new column
ALTER TABLE movies
ADD COLUMN director VARCHAR(100);

-- Add multiple columns at once
ALTER TABLE movies
ADD COLUMN budget DECIMAL(12, 2),
ADD COLUMN box_office DECIMAL(12, 2);

-- Add columns with default values
ALTER TABLE movies
ADD COLUMN rating VARCHAR(10) DEFAULT 'pg-13';

-- Add column with NOT NULL constraints
ALTER TABLE movies
ADD COLUMN duration_minutes INTEGER NOT NULL DEFAULT 120;

-- Drop a single column
ALTER TABLE movies
DROP COLUMN budget;

-- Drop multiple columns
ALTER TABLE movies
DROP COLUMN box_office,
DROP COLUMN duration_minutes;

-- Drop column with CASCADE (remove dependent objects)
ALTER TABLE movies
DROP COLUMN director CASCADE;

-- Rename a column
ALTER TABLE movies
RENAME release_date TO release_year;

-- Change column data type
ALTER TABLE movies
ALTER COLUMN release_year TYPE SMALLINT;

-- Change with USING clause for complex conversion
ALTER TABLE movies
ALTER COLUMN rating TYPE VARCHAR(20)
USING rating::VARCHAR(20);

-- Change column to allow more precision
ALTER TABLE movies
ALTER COLUMN release_year TYPE NUMERIC(4, 0);

-- Set a default value
ALTER TABLE movies
ALTER COLUMN rating SET DEFAULT 'Not rated';

-- Drop default value
ALTER TABLE movies
ALTER COLUMN rating DROP DEFAULT;

-- Set default with expression
ALTER TABLE movies
ADD COLUMN added_date DATE DEFAULT CURRENT_DATE;

-- Drop and reset default
ALTER TABLE movies
ALTER COLUMN added_date DROP DEFAULT;

ALTER TABLE movies
ALTER COLUMN added_date SET DEFAULT NOW();

-- Add NOT NULL constraint (ensure no existing NULL values first)
ALTER TABLE movies
ALTER COLUMN film_title SET NOT NULL;

-- drop NOT NULL constraint
ALTER TABLE movies
ALTER COLUMN rating DROP NOT NULL;

-- Example workflow: handle existing NULL values before adding constraint
-- STEP 1: creating the table
ALTER TABLE movies
ADD COLUMN director VARCHAR(100);

-- STEP 2: addinh NULL value to director to show
-- How to handle NULL values before adding NOT NULL constraint
INSERT INTO movies (title, release_year) VALUES
('Avengers Dooms  Day', 2026);

-- STEP 3: setting all NULL directors to "Unknown"
UPDATE movies
SET director = 'Unknown'
WHERE director IS NULL;

-- STEP 4: finally adding the NOT NULL constraint
ALTER TABLE movies
ALTER COLUMN director SET NOT NULL;

-- Setting default for "unknown" and make NOT NULL
ALTER TABLE movies
ALTER COLUMN director SET DEFAULT 'unknown';

ALTER TABLE movies
ALTER COLUMN director SET NOT NULL;

-- Rename the entire table
ALTER TABLE movies
RENAME TO films;

-- Renaming it back
ALTER TABLE films
RENAME TO movies;


-- CASE Expressions
-- CASE expressions allow conditional logic in SQL queries - like if/else statements.

-- Create sample data
CREATE TABLE viewer_activity (
  activity_id SERIAL PRIMARY KEY,
  user_id INTEGER,
  movie_id INTEGER,
  watch_percentage INTEGER,
  watched_date DATE
);

INSERT INTO viewer_activity (user_id, movie_id, watch_percentage, watched_date) VALUES
(1, 101, 100, '2025-01-01'),
(2, 102, 45, '2025-01-02'),
(3, 103, 75, '2025-01-02'),
(4, 104, 20, '2025-01-03'),
(5, 105, 90, '2025-01-03');

-- Simple CASE: categorize viewing behavior
SELECT
  activity_id,
  user_id,
  watch_percentage,
  CASE
    WHEN watch_percentage >= 90 THEN 'Completed'
    WHEN watch_percentage >= 50 THEN 'Partial'
    WHEN watch_percentage >= 20 THEN 'Started'
    ELSE 'Barely Watched'
  END AS view_status
FROM viewer_activity;

--  CASE in SELECT with Multiple Conditions

-- Create sample data
CREATE TABLE platform_movies (
  movie_id SERIAL PRIMARY KEY,
  title VARCHAR(200),
  genre VARCHAR(50),
  rating DECIMAL(3, 1),
  release_year INTEGER,
  content_rating VARCHAR(10)
);

INSERT INTO platform_movies (title, genre, rating, release_year, content_rating) VALUES
('Stellar Voyage', 'Sci-Fi', 8.7, 2023, 'PG-13'),
('Dark Alley', 'Thriller', 7.2, 2022, 'R'),
('Laugh Factory', 'Comedy', 6.5, 2024, 'PG'),
('Epic Quest', 'Fantasy', 9.1, 2023, 'PG-13'),
('True Crime Story', 'Documentary', 8.0, 2024, 'R');

-- Complex CASE with multiple conditions
SELECT title, genre, rating, content_rating,
CASE
  WHEN rating >= 9.0 THEN 'Must Watch'
  WHEN rating >= 8.0 AND content_rating IN ('pg', 'pg-13') THEN 'Family Friendly Hit'
  WHEN rating >= 7.0 THEN 'Worth Watching'
  when rating >= 6.0 then 'Average'
  ELSE 'Skip'
END AS recommendation,
CASE
  WHEN release_year >= 2024 THEN 'New Release'
  WHEN release_year >= 2020 THEN 'Recent'
  ELSE 'Catalog'
END AS recency
FROM platform_movies;



-- CASE in WHERE Clause
-- Find movies based on conditional criteria
SELECT title, genre, rating FROM platform_movies WHERE
CASE
  WHEN genre = 'Documentary' THEN rating >= 7.5
  WHEN genre = 'Comedy' THEN rating >= 6.0
  ELSE rating >= 8.0
END;



-- CASE in ORDER BY
-- Custom sorting logic
SELECT title, genre, rating FROM platform_movies ORDER BY
CASE
  WHEN genre = 'Fantasy' THEN 1
  WHEN genre = 'Sci-Fi' THEN 2
  WHEN genre = 'Thriller' THEN 3
  ELSE 4
END,
rating DESC;



-- CASE in Aggregations
-- Count movies by category
SELECT
  COUNT(*) AS total_movies,
  COUNT(CASE WHEN rating >= 8.0 THEN 1 END) AS highly_rated,
  COUNT(CASE WHEN rating < 7.0 THEN 1 END) AS low_rated,
  COUNT(CASE WHEN content_rating = 'R' THEN 1 END) AS mature_content
FROM platform_movies;



-- Calculate average rating by content category
SELECT
  content_rating,
  ROUND(AVG(CASE WHEN genre = 'Sci-Fi' THEN rating END), 1) AS avg_scifi_rating,
  ROUND(AVG(CASE WHEN genre = 'Comedy' THEN rating END), 1) AS avg_comedy_rating,
  ROUND(AVG(rating), 1) AS overall_rating
FROM platform_movies
GROUP BY content_rating;



-- Nested CASE Expressions
-- Complex recommendation engine
SELECT title, genre, rating, release_year,
CASE
  WHEN rating >= 8.5 THEN
    CASE
      WHEN release_year >= 2024 THEN 'Trending Masterpiece'
      WHEN release_year >= 2022 THEN 'Recent Classic'
      ELSE 'Timeless Gem'
    END
  WHEN rating >= 7.0 THEN
    CASE
      WHEN genre IN ('Sci-Fi', 'Fantasy') THEN 'Solid Genre Pick'
      ELSE 'Good Watch'
    END
  ELSE 'Filler Content'
END AS flatform_tag
FROM platform_movies;



-- CASE with UPDATE
-- Update records conditionally

-- My content_rating is 10 char thats why updateing
-- You can skip if yours is bigger
ALTER TABLE platform_movies
ALTER COLUMN content_rating TYPE VARCHAR(20);

-- Update records conditionally
UPDATE platform_movies
SET content_rating = 
CASE
  WHEN rating >= 8.0 AND content_rating = 'R' THEN 'R - Premium'
  WHEN rating < 6.5 THEN content_rating || ' - Limited'
  ELSE content_rating
END;

-- Verify the update
SELECT title, rating, content_rating FROM platform_movies;



-- CASE with INSERT
-- Insert with conditional values
INSERT INTO platform_movies (title, genre, rating, release_year, content_rating) VALUES
('New Action Film', 'Action', 7.5, 2025,
  CASE
    WHEN 7.5 >= 8.0 THEN 'Premium'
    ELSE 'Standard'
  END
);
-- in api dont hardcode the value like 7.5 >= 8.0 check the parameter
-- EXAMPLE: CASE WHEN $3 >= 8.0 THEN 'Premium' ELSE 'Standard' END
