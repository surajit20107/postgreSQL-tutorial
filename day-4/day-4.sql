--------------- ONE-TO-ONE Relationship ---------------

-- Create table
CREATE TABLE stream_users (
  id SERIAL PRIMARY KEY,
  username VARCHAR(50) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE user_preferences (
  id SERIAL PRIMARY KEY,
  user_id INTEGER UNIQUE NOT NULL, -- UNIQUE makes it one-to-one
  theme VARCHAR(20) DEFAULT 'Dark',
  autoplay BOOLEAN DEFAULT FALSE,
  subtitle_language VARCHAR(20) DEFAULT 'English',
  FOREIGN KEY(user_id) REFERENCES stream_users(id) ON DELETE CASCADE
);

-- Insert data
INSERT INTO stream_users (username, email) VALUES
('cinephile_jane', 'jane@email.com'),
('binge_watcher_bob', 'bob@email.com');

INSERT INTO user_preferences (user_id, theme, autoplay) VALUES
(1, 'dark', true),
(2, 'light', false);

-- View user with their preferences
SELECT * FROM stream_users;
SELECT * FROM user_preferences;


--------------- ONE-TO-MANY Relationship ---------------

-- Create table
CREATE TABLE directors (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  birth_year INTEGER,
  nationality VARCHAR(50)
);

CREATE TABLE director_movies (
  movie_id SERIAL PRIMARY KEY,
  title VARCHAR(200) NOT NULL,
  director_id INTEGER NOT NULL,  -- No UNIQUE here, allows multiple movies per director
  release_year INTEGER,
  budget DECIMAL(12, 2),
  FOREIGN KEY (director_id) REFERENCES directors(id) ON DELETE RESTRICT
);

-- Insert directors
INSERT INTO directors (name, birth_year, nationality) VALUES
('Christopher Nolan', 1970, 'British-American'),
('Greta Gerwig', 1983, 'American'),
('Denis Villeneuve', 1967, 'Canadian');

-- Insert movies (multiple movies per director)
INSERT INTO director_movies (title, director_id, release_year, budget) VALUES
('Inception', 1, 2010, 160000000),
('Interstellar', 1, 2014, 165000000),
('Dunkirk', 1, 2017, 100000000),
('Lady Bird', 2, 2017, 10000000),
('Little Women', 2, 2019, 40000000),
('Arrival', 3, 2016, 47000000),
('Blade Runner 2049', 3, 2017, 150000000);

-- View all directors
SELECT * FROM directors;

-- View all movies
SELECT * FROM director_movies;

-- Count movies per director
SELECT director_id, COUNT(*) AS movie_count
FROM director_movies
GROUP BY director_id;



--------------- MANY-TO-MANY Relationship ---------------

-- First main table
CREATE TABLE actors (
  actor_id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  birth_year INTEGER,
  country VARCHAR(50)
);

-- Insert actors
INSERT INTO actors (name, birth_year, country) VALUES
('Leonardo DiCaprio', 1974, 'USA'),
('Marion Cotillard', 1975, 'France'),
('Tom Hardy', 1977, 'UK'),
('Anne Hathaway', 1982, 'USA'),
('Matthew McConaughey', 1969, 'USA');

-- Second main table
CREATE TABLE films (
  film_id SERIAL PRIMARY KEY,
  title VARCHAR(200) NOT NULL,
  release_year INTEGER,
  genre VARCHAR(50)
);

-- Insert films
INSERT INTO films (title, release_year, genre) VALUES
('Inception', 2010, 'Sci-Fi'),
('The Dark Knight Rises', 2012, 'Action'),
('Interstellar', 2014, 'Sci-Fi'),
('Dunkirk', 2017, 'War');

-- Junction table (bridges the many-to-many relationship)
CREATE TABLE film_cast (
  cast_id SERIAL PRIMARY KEY,
  film_id INTEGER NOT NULL,
  actor_id INTEGER NOT NULL,
  character_name VARCHAR(100),
  role_type VARCHAR(20) DEFAULT 'supporting',
  FOREIGN KEY (film_id) REFERENCES films(film_id) ON DELETE CASCADE,
  FOREIGN KEY (actor_id) REFERENCES actors(actor_id) ON DELETE CASCADE,
  UNIQUE(film_id, actor_id)  -- Prevents same actor being cast twice in same film
);

-- Create the many-to-many relationships through the junction table
INSERT INTO film_cast (film_id, actor_id, character_name, role_type) VALUES
-- Inception has 3 actors
(1, 1, 'Dom Cobb', 'lead'),
(1, 2, 'Mal Cobb', 'supporting'),
(1, 3, 'Eames', 'supporting'),
-- The Dark Knight Rises has 2 actors
(2, 3, 'Bane', 'lead'),
(2, 4, 'Catwoman', 'lead'),
-- Interstellar has 2 actors
(3, 4, 'Brand', 'supporting'),
(3, 5, 'Cooper', 'lead'),
-- Dunkirk has 1 actor
(4, 3, 'Farrier', 'supporting');

-- View all actors
SELECT * FROM actors;

-- View all films
SELECT * FROM films;

-- View all casting relationships
SELECT * FROM film_cast;

-- Find how many films each actor has
SELECT actor_id, COUNT(*) AS film_count
FROM film_cast
GROUP BY actor_id
ORDER BY film_count DESC;

-- Find how many actors each film has
SELECT film_id, COUNT(*) AS actor_count
FROM film_cast
GROUP BY film_id
ORDER BY actor_count DESC;
