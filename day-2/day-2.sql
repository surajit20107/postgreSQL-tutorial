-- ============================================================
-- Day 2: table, data types, constraints, SELECT, clauses
-- Table: course_enrollments
-- ============================================================

-- Create the table.
-- Each line has a column name and a data type.
-- Constraints after the type keep bad data out of the table.
CREATE TABLE course_enrollments(
  enrollment_id SERIAL PRIMARY KEY,          -- auto number, unique and not empty
  student_name VARCHAR(50) NOT NULL,         -- must have a value
  email VARCHAR(100) UNIQUE NOT NULL,        -- must have a value, no duplicates
  course_name VARCHAR(50) NOT NULL,          -- must have a value
  level VARCHAR(20),                         -- free text for now; see ENUM at the end
  price NUMERIC(8, 2) CHECK (price > 0),     -- money, must be above 0
  enrolled_on DATE DEFAULT CURRENT_DATE,     -- uses today's date if not given
  completion_status BOOLEAN DEFAULT FALSE,   -- starts as not complete
  rating INT CHECK (rating BETWEEN 1 AND 5), -- 1 to 5; NULL is still allowed
  course_meta JSONB,                         -- mixed course details as JSON
  skills TEXT[]                              -- list of skill names
);

-- Insert 12 students.
-- Columns with a DEFAULT value can be left out; they get the default.
-- NULL means the student has not rated the course yet.
INSERT INTO course_enrollments 
(student_name, email, course_name, level, price, enrolled_on, completion_status, rating, course_meta, skills)
VALUES
('Alice Johnson', 'alice2.johnson@email.com', 'Python Programming', 'Beginner', 499.00, '2024-01-15', TRUE, 5, 
 '{"instructor": "Dr. Smith", "duration_weeks": 8, "lessons": 24, "certificate": true}', 
 ARRAY['Python', 'OOP', 'File Handling', 'Error Handling']),

('Bob Williams', 'bob.williams@email.com', 'Web Development Bootcamp', 'Intermediate', 1999.00, '2024-02-20', FALSE, NULL, 
 '{"instructor": "Jane Doe", "duration_weeks": 12, "lessons": 60, "certificate": true, "projects": 5}', 
 ARRAY['HTML', 'CSS', 'JavaScript', 'React', 'Node.js']),

('Carol Martinez', 'carol.martinez@email.com', 'Data Science Fundamentals', 'Beginner', 799.50, '2024-03-05', TRUE, 4, 
 '{"instructor": "Prof. Lee", "duration_weeks": 10, "lessons": 30, "tools": ["Pandas", "NumPy", "Matplotlib"]}', 
 ARRAY['Statistics', 'Pandas', 'Data Visualization', 'SQL']),

('David Chen', 'david.chen@email.com', 'Machine Learning Advanced', 'Advanced', 3499.99, '2024-03-18', FALSE, NULL, 
 '{"instructor": "Dr. Patel", "duration_weeks": 16, "lessons": 48, "prerequisites": ["Python", "Statistics"]}', 
 ARRAY['TensorFlow', 'Neural Networks', 'Deep Learning', 'Model Deployment']),

('Emma Brown', 'emma.brown@email.com', 'SQL for Beginners', 'Beginner', 299.99, '2024-04-01', TRUE, 5, 
 '{"instructor": "Mark Thompson", "duration_weeks": 4, "lessons": 12, "database": "PostgreSQL"}', 
 ARRAY['SELECT', 'JOINs', 'Subqueries', 'Indexing']),

-- Same course and price as Bob, but a different student.
('Noah Harris', 'noah.harris@email.com', 'Web Development Bootcamp', 'Intermediate', 1999.00, '2024-07-10', TRUE,  4,
 '{"instructor": "Jane Doe", "duration_weeks": 12, "lessons": 60, "projects": 5}',
 ARRAY['HTML', 'CSS', 'JavaScript', 'React']),

('Frank Davis', 'frank.davis@email.com', 'Cloud Computing with AWS', 'Intermediate', 1299.00, '2024-04-12', FALSE, 4, 
 '{"instructor": "Sarah Kim", "duration_weeks": 8, "lessons": 32, "certification_prep": true}', 
 ARRAY['EC2', 'S3', 'Lambda', 'IAM', 'CloudFormation']),

-- Same course and price as Alice.
('Mia Turner', 'mia.turner@email.com', 'Python Programming', 'Beginner', 499.00, '2024-07-02', FALSE, NULL,
 '{"instructor": "Dr. Smith", "duration_weeks": 8, "lessons": 24, "certificate": true}',
 ARRAY['Python', 'OOP', 'Error Handling']),

('Grace Wilson', 'grace.wilson@email.com', 'UI/UX Design Principles', 'Beginner', 649.99, '2024-05-03', TRUE, 4, 
 '{"instructor": "Alex Rivera", "duration_weeks": 6, "lessons": 18, "tools": ["Figma", "Adobe XD"]}', 
 ARRAY['Wireframing', 'Prototyping', 'User Research', 'Design Systems']),

('Henry Moore', 'henry.moore@email.com', 'DevOps Engineering', 'Advanced', 2799.00, '2024-05-15', FALSE, NULL, 
 '{"instructor": "Dr. Nguyen", "duration_weeks": 14, "lessons": 42, "labs": 10}', 
 ARRAY['Docker', 'Kubernetes', 'CI/CD', 'Terraform', 'Monitoring']),

('Isabella Taylor', 'isabella.taylor@email.com', 'JavaScript Mastery', 'Intermediate', 899.99, '2024-06-01', TRUE, 5, 
 '{"instructor": "Chris Anderson", "duration_weeks": 10, "lessons": 35, "projects": 3}', 
 ARRAY['ES6+', 'Async/Await', 'DOM Manipulation', 'Closures']),

('Jack Thomas', 'jack.thomas@email.com', 'Cybersecurity Basics', 'Beginner', 749.00, '2024-06-10', FALSE, 3, 
 '{"instructor": "Dr. Okafor", "duration_weeks": 6, "lessons": 20, "hands_on_labs": true}', 
 ARRAY['Network Security', 'Encryption', 'Firewalls', 'Incident Response']);

-- Read all rows and all columns.
SELECT * FROM course_enrollments;

-- Read one key from the JSONB column.
-- ->> returns text. Use -> if you need the JSON value itself.
SELECT course_meta ->> 'instructor' FROM course_enrollments;

-- Check one item in an array.
-- ANY is easy to read for one value; good for small and medium tables.
SELECT * FROM course_enrollments WHERE 'React' = ANY(skills);
-- OR: @> asks "does the list contain this list?"
SELECT * FROM course_enrollments WHERE skills @> ARRAY['React'];
-- @> with two items returns rows that have BOTH skills.
-- Example: ARRAY['React', 'HTML'] returns rows with "React" AND "HTML".
SELECT * FROM course_enrollments WHERE skills @> ARRAY['React', 'HTML'];

-- ENUM: a column that only accepts a fixed list of values.
-- CREATE TYPE makes the list.
CREATE TYPE course_level AS ENUM('Beginner', 'Intermediate', 'Advanced');

-- Change the level column from free text to the ENUM type.
-- USING converts the old text values; each one must match the list.
ALTER TABLE course_enrollments
ALTER COLUMN level TYPE course_level
USING level::course_level;

-- DISTINCT: remove duplicate values from the result.
-- Returns each level one time only.
SELECT DISTINCT level FROM course_enrollments;

-- ORDER BY: sort the result. DESC = big to small (highest price first).
SELECT student_name, price FROM course_enrollments ORDER BY price DESC;

-- ORDER BY + LIMIT: newest 5 enrollments first.
SELECT * FROM course_enrollments ORDER BY enrolled_on DESC LIMIT 5;

-- LIKE: match text with a pattern.
-- % = any number of characters (including zero).
-- _ = exactly one character.

-- Names that start with 'L'.
SELECT * FROM course_enrollments WHERE student_name LIKE 'L%';

-- Names that end with 'er'.
SELECT * FROM course_enrollments WHERE student_name LIKE '%er';

-- Names that contain 'ia' anywhere.
SELECT * FROM course_enrollments WHERE student_name LIKE '%ia%';

-- 10 underscores + 's' = 11 characters:
-- the first 10 characters can be anything, the 11th must be 's'.
SELECT * FROM course_enrollments WHERE student_name LIKE '__________s';

-- 'Mi' + 8 underscores = 10 characters:
-- the name starts with 'Mi' and is exactly 10 characters long.
SELECT * FROM course_enrollments WHERE student_name LIKE 'Mi________';

-- NOT LIKE: exclude names that end with 's'.
SELECT * FROM course_enrollments WHERE student_name NOT LIKE '%s';

-- ILIKE: same as LIKE, but ignores upper and lower case (PostgreSQL).
SELECT * FROM course_enrollments WHERE student_name ILIKE 'l%';

-- ============================================================
-- Operators and conditions (examples + practice)
-- WHERE keeps only the rows where the condition is TRUE.
-- ============================================================

-- Equal to: BEGINNER students only.
-- Returns 6 rows: Alice, Carol, Emma, Mia, Grace, Jack.
SELECT student_name, level FROM course_enrollments WHERE level = 'Beginner';

-- Not equal to: everyone who is not a beginner.
-- Returns 6 rows. Beginner rows are left out.
SELECT student_name, level FROM course_enrollments WHERE level <> 'Beginner';

-- Greater than: price above 1000.
-- Returns 5 rows: Bob, David, Noah, Frank, Henry.
SELECT student_name, price FROM course_enrollments WHERE price > 1000;

-- Less than: price below 500.
-- Returns 3 rows: Alice, Emma, Mia.
SELECT student_name, price FROM course_enrollments WHERE price < 500;

-- Greater than or equal to: rating 4 or 5.
-- NULL ratings are not included, because NULL is not a number.
SELECT student_name, rating FROM course_enrollments WHERE rating >= 4;

-- Less than or equal to: price 499.00 or less.
-- Returns 3 rows: Alice, Emma, Mia.
SELECT student_name, price FROM course_enrollments WHERE price <= 499.00;

-- BETWEEN: a range. Both ends are included (same as >= 500 AND <= 1500).
SELECT student_name, price FROM course_enrollments WHERE price BETWEEN 500 AND 1500;

-- IN: the value must be in the list.
SELECT student_name, level FROM course_enrollments WHERE level IN ('Beginner', 'Advanced');

-- NOT IN: the value must not be in the list.
SELECT student_name, level FROM course_enrollments WHERE level NOT IN ('Beginner');

-- IS NULL: rows where the rating is empty (student has not rated yet).
-- Returns 4 rows: Bob, David, Mia, Henry.
SELECT student_name, rating FROM course_enrollments WHERE rating IS NULL;

-- IS NOT NULL: rows that have a rating.
-- Do not use "= NULL"; it never matches.
SELECT student_name, rating FROM course_enrollments WHERE rating IS NOT NULL;

-- AND: both conditions must be true.
-- Beginner courses cheaper than 800.
SELECT student_name, level, price
FROM course_enrollments
WHERE level = 'Beginner' AND price < 800;

-- OR: at least one condition must be true.
-- Advanced or Intermediate students.
SELECT student_name, level
FROM course_enrollments
WHERE level = 'Advanced' OR level = 'Intermediate';

-- NOT: reverse the condition.
-- Students who have not completed the course.
-- Returns 6 rows: Bob, David, Mia, Frank, Henry, Jack.
SELECT student_name, completion_status
FROM course_enrollments
WHERE NOT completion_status;

-- Brackets: control the order of AND and OR.
-- Beginner AND (cheap OR rated 5).
SELECT student_name, level, price, rating
FROM course_enrollments
WHERE level = 'Beginner' AND (price < 500 OR rating = 5);

-- ============================================================
-- Aggregate functions: many rows -> one value
-- They skip NULL values.
-- ============================================================

-- COUNT(*): count all rows. Returns 12.
SELECT COUNT(*) AS total_students FROM course_enrollments;

-- COUNT(column): count rows where the column is not NULL.
-- Returns 8 (4 students have no rating).
SELECT COUNT(rating) AS rated_students FROM course_enrollments;

-- COUNT(DISTINCT column): count different values only. Returns 3.
SELECT COUNT(DISTINCT level) AS level_count FROM course_enrollments;

-- SUM: add all prices. Returns 15992.46.
SELECT SUM(price) AS total_price FROM course_enrollments;

-- AVG: average price. Returns 1332.705.
SELECT AVG(price) AS avg_price FROM course_enrollments;

-- ROUND(value, 2): keep 2 digits after the point. Returns 1332.71.
SELECT ROUND(AVG(price), 2) AS avg_price FROM course_enrollments;

-- MIN and MAX: smallest and biggest price.
-- Returns 299.99 and 3499.99.
SELECT MIN(price) AS min_price, MAX(price) AS max_price FROM course_enrollments;

-- AVG(rating): NULL ratings are skipped, so it divides by 8.
-- Sum = 34, 34 / 8 = 4.25.
SELECT AVG(rating) AS avg_rating FROM course_enrollments;

-- MIN and MAX rating. Returns 3 and 5.
SELECT MIN(rating) AS min_rating, MAX(rating) AS max_rating FROM course_enrollments;

-- Count completed students only: filter rows with WHERE first.
-- Returns 6.
SELECT COUNT(*) AS completed_students
FROM course_enrollments
WHERE completion_status = TRUE;

-- GROUP BY: one group for each level, then count and sum each group.
-- Advanced: 2 students, 6298.99
-- Intermediate: 4 students, 6196.99
-- Beginner: 6 students, 3496.48
SELECT level, COUNT(*) AS students, SUM(price) AS total_price
FROM course_enrollments
GROUP BY level
ORDER BY total_price DESC;

-- GROUP BY with AVG per group.
-- Beginner: 4.20, Intermediate: 4.33, Advanced: NULL (no ratings)
SELECT level, COUNT(rating) AS rated, AVG(rating) AS avg_rating
FROM course_enrollments
GROUP BY level;

-- HAVING: filter the groups after GROUP BY.
-- Levels with more than 3 students: Beginner and Intermediate.
SELECT level, COUNT(*) AS students
FROM course_enrollments
GROUP BY level
HAVING COUNT(*) > 3;

-- WHERE + GROUP BY + HAVING in one query.
-- Completed students, per level, only levels with more than 1 student.
SELECT level, COUNT(*) AS completed_students
FROM course_enrollments
WHERE completion_status = TRUE
GROUP BY level
HAVING COUNT(*) > 1;

SELECT * FROM course_enrollments WHERE course_name IN ('Python Programming', 'JavaScript Mastery');

SELECT * FROM course_enrollments WHERE skills && ARRAY['Python', 'Closures'];

SELECT course_name, ROUND(AVG(rating), 1) AS avg_rating
FROM course_enrollments
WHERE rating IS NOT NULL
GROUP BY course_name;
  
SELECT course_name, ROUND(AVG(rating), 1) AS avg_rating
FROM course_enrollments
GROUP BY course_name
HAVING AVG(rating) IS NOT NULL;

-- ============================================================
-- String functions: change or read text values
-- They run on each row. They do not change the table data.
-- ============================================================

-- UPPER: all letters in upper case.
SELECT student_name, UPPER(student_name) AS upper_name FROM course_enrollments;

-- LOWER: all letters in lower case.
SELECT student_name, LOWER(student_name) AS lower_name FROM course_enrollments;

-- LENGTH: number of characters in the text.
SELECT student_name, LENGTH(student_name) AS name_length FROM course_enrollments;

-- CONCAT: join two or more values into one text.
-- It takes any type, e.g. DATE, and ignores NULL (treats it as empty).
SELECT CONCAT(student_name, ' enrolled in ', enrolled_on) AS info FROM course_enrollments;

-- || : join text too. It is shorter than CONCAT.
-- Use it when both sides are text or a value that converts to text.
SELECT student_name || ' enrolled in ' || enrolled_on AS info FROM course_enrollments;

-- SUBSTRING: take part of the text.
-- SUBSTRING(text FROM start FOR count). Position 1 is the first character.
-- 'Alice Johnson' -> 'Alice'.
SELECT student_name, SUBSTRING(student_name FROM 1 FOR 5) AS first_part FROM course_enrollments;

-- SUBSTR: the same as SUBSTRING, with commas.
SELECT student_name, SUBSTR(student_name, 1, 5) AS first_part FROM course_enrollments;

-- LEFT and RIGHT: take the first or the last N characters.
-- 'Alice Johnson' -> 'Ali' and 'son'.
SELECT student_name, LEFT(student_name, 3) AS first_3, RIGHT(student_name, 3) AS last_3
FROM course_enrollments;

-- TRIM: remove spaces from both ends of the text.
-- Use it to clean values that came in with extra spaces.
SELECT TRIM('   SQL is fun   ') AS cleaned;

-- TRIM on a column: the name stays as it is, extra spaces are removed.
SELECT TRIM(student_name) AS trimmed_name FROM course_enrollments;

-- LTRIM = left only, RTRIM = right only.
SELECT LTRIM('   left') AS no_left_space, RTRIM('right   ') AS no_right_space;

-- TRIM with a chosen character instead of space.
-- BOTH, LEADING or TRAILING choose which side to cut.
SELECT TRIM(BOTH 'x' FROM 'xxSQLxx') AS both_side;
SELECT TRIM(LEADING '0' FROM '007') AS leading_zero, TRIM(TRAILING '0' FROM '700') AS trailing_zero;

-- REPLACE: swap every match of a text with another text.
SELECT course_name, REPLACE(course_name, 'Bootcamp', 'Course') AS short_name
FROM course_enrollments;

-- POSITION: where the text starts in another text. Returns 0 if it is not there.
-- 'Alice Johnson' -> 6 (the space is after 5 letters).
SELECT student_name, POSITION(' ' IN student_name) AS space_pos FROM course_enrollments;

-- STRPOS: the same as POSITION, with commas.
SELECT student_name, STRPOS(student_name, 'a') AS first_a FROM course_enrollments;

-- INITCAP: first letter of each word in upper case, the rest in lower case.
SELECT INITCAP(LOWER(course_name)) AS title_name FROM course_enrollments;

-- LPAD and RPAD: add characters to the left or right to reach a length.
-- 'Alice Johnson' to 20 characters with '.' on the right.
SELECT student_name, LPAD(student_name, 20, '.') AS padded FROM course_enrollments;
SELECT student_name, RPAD(student_name, 20, '.') AS padded FROM course_enrollments;

-- REVERSE: read the text backwards.
-- 'Alice Johnson' -> 'nosnoJ ecilA'.
SELECT student_name, REVERSE(student_name) AS reversed FROM course_enrollments;

-- Combine functions: take the first 3 letters of the name in upper case.
SELECT student_name, UPPER(LEFT(student_name, 3)) AS short_code FROM course_enrollments;

-- Find students whose name has 12 characters or more.
SELECT student_name, LENGTH(student_name) AS name_length
FROM course_enrollments
WHERE LENGTH(student_name) >= 12;
