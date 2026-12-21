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
