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



-------------------- PRIMARY KEY --------------------

-- Single column primary key (most common)
CREATE TABLE streaming_platforms (
  platform_id SERIAL PRIMARY KEY,  -- Auto-incrementing primary key
  platform_name VARCHAR(50) NOT NULL,
  founded_year INTEGER
);

INSERT INTO streaming_platforms (platform_name, founded_year) VALUES
('StreamFlix', 2010),
('WatchNow', 2015),
('VideoHub', 2018);

SELECT * FROM streaming_platforms;



-- Composite primary key (multiple columns together form the key)
CREATE TABLE subscription_history (
  user_id INTEGER,
  plan_change_date DATE,
  new_plan VARCHAR(30),
  PRIMARY KEY (user_id, plan_change_date)  -- Both columns together are unique
);

INSERT INTO subscription_history VALUES
(1, '2024-01-15', 'Basic'),
(1, '2024-06-20', 'Premium'),  -- Same user, different date (allowed)
(2, '2024-01-15', 'Standard'); -- Different user, same date (allowed)
-- (1, '2024-01-15', 'Pro') would fail - duplicate composite key

SELECT * FROM subscription_history;

CREATE TABLE content_ratings (
  rating_code VARCHAR(10),
  description TEXT
);

-- Add primary key constraint after table creation
ALTER TABLE content_ratings
ADD PRIMARY KEY (rating_code);

INSERT INTO content_ratings VALUES
('G', 'General Audiences'),
('PG', 'Parental Guidance'),
('PG-13', 'Parents Strongly Cautioned'),
('R', 'Restricted');

SELECT * FROM content_ratings;



-------------------- FOREIGN KEY --------------------

-- Parent table (must be created first)
CREATE TABLE subscribers (
  subscriber_id SERIAL PRIMARY KEY,
  email VARCHAR(100) UNIQUE NOT NULL,
  username VARCHAR(50) NOT NULL,
  join_date DATE DEFAULT CURRENT_DATE
);

-- Another parent table
CREATE TABLE subscription_plans (
  plan_id SERIAL PRIMARY KEY,
  plan_name VARCHAR(30) NOT NULL,
  monthly_price DECIMAL(5, 2) NOT NULL,
  max_screens INTEGER DEFAULT 1
);

-- Child table with foreign keys
CREATE TABLE active_subscriptions (
  subscription_id SERIAL PRIMARY KEY,
  subscriber_id INTEGER NOT NULL,
  plan_id INTEGER NOT NULL,
  start_date DATE DEFAULT CURRENT_DATE,
  auto_renew BOOLEAN DEFAULT true,
  
  -- Foreign key constraints
  FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id),
  FOREIGN KEY (plan_id) REFERENCES subscription_plans(plan_id)
);

-- Insert parent data first
INSERT INTO subscribers (email, username) VALUES
('alice@example.com', 'alice_movies'),
('bob@example.com', 'bob_streams');

INSERT INTO subscription_plans (plan_name, monthly_price, max_screens) VALUES
('Basic', 9.99, 1),
('Standard', 14.99, 2),
('Premium', 19.99, 4);

-- Now insert child data (referencing parent IDs)
INSERT INTO active_subscriptions (subscriber_id, plan_id) VALUES
(1, 3),  -- Alice has Premium plan
(2, 2);  -- Bob has Standard plan

-- Below query would fail - subscriber_id 999 doesn't exist
-- INSERT INTO active_subscriptions (subscriber_id, plan_id) VALUES (999, 1);

-- View the data
SELECT * FROM subscribers;
SELECT * FROM subscription_plans;
SELECT * FROM active_subscriptions;



-- Foreign Key Actions (ON DELETE and ON UPDATE)

-- ON DELETE CASCADE: Delete child records when parent is deleted
CREATE TABLE streaming_devices (
  device_id SERIAL PRIMARY KEY,
  subscriber_id INTEGER NOT NULL,
  device_name VARCHAR(50),
  device_type VARCHAR(30),
  registered_date DATE DEFAULT CURRENT_DATE,
  
  FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id) 
      ON DELETE CASCADE  -- If subscriber deleted, delete their devices too
      ON UPDATE CASCADE  -- If subscriber_id changes, update device records
);

INSERT INTO streaming_devices (subscriber_id, device_name, device_type) VALUES
(1, 'Living Room TV', 'Smart TV'),
(1, 'iPhone 12', 'Mobile'),
(2, 'Laptop', 'Computer');

-- If we delete subscriber 1, their 2 devices are automatically deleted
-- DELETE FROM subscribers WHERE subscriber_id = 1;


-- ON DELETE SET NULL: Keep child records but remove parent reference
CREATE TABLE watchlist (
  watchlist_id SERIAL PRIMARY KEY,
  subscriber_id INTEGER,
  movie_title VARCHAR(200),
  added_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  priority INTEGER DEFAULT 5,
  
  FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id) 
      ON DELETE SET NULL  -- If subscriber deleted, keep watchlist but set subscriber_id to NULL
);

INSERT INTO watchlist (subscriber_id, movie_title, priority) VALUES
(1, 'Inception', 10),
(2, 'Interstellar', 8);

-- If we delete subscriber 1, their watchlist entry remains but subscriber_id becomes NULL

-- ON DELETE RESTRICT: Prevent deletion if child records exist
CREATE TABLE payment_methods (
  payment_id SERIAL PRIMARY KEY,
  subscriber_id INTEGER NOT NULL,
  card_type VARCHAR(20),
  card_last_four CHAR(4),
  expiry_date DATE,
  
  FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id) 
      ON DELETE RESTRICT  -- Cannot delete subscriber if they have payment methods
);

INSERT INTO payment_methods (subscriber_id, card_type, card_last_four, expiry_date) VALUES
(1, 'Visa', '1234', '2026-12-31'),
(2, 'Mastercard', '5678', '2027-06-30');

-- This would fail - cannot delete subscriber because payment method exists
-- DELETE FROM subscribers WHERE subscriber_id = 1;
-- Must delete payment method first, then subscriber

-- ON DELETE NO ACTION (default): Similar to RESTRICT
-- ON DELETE SET DEFAULT: Set to default value when parent is deleted

SELECT * FROM streaming_devices;
SELECT * FROM watchlist;
SELECT * FROM payment_methods;
