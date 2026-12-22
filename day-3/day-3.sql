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





