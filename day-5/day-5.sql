-- Create school DB
-- CREATE DATABASE school;

-- Create classes table
CREATE TABLE classes (
  class_id INT PRIMARY KEY,
  class_name VARCHAR(50) NOT NULL
);

--  Create students table
CREATE TABLE students (
  student_id INT PRIMARY KEY,
  name VARCHAR(50) NOT NULL,
  class_id INT
);

-- Insert data to classes table
INSERT INTO classes (class_id, class_name) VALUES
(101, 'JavaScript'),
(102, 'Python'),
(103, 'Java');

-- Insert data to students table
INSERT INTO students (student_id, name, class_id) VALUES
(1, 'Rahul', 101),
(2, 'Anjali', 102),
(3, 'Aman', 101),
(4, 'Neha', NULL);

-- Get data from classes table
SELECT * FROM classes;

-- Get data from students table
SELECT * FROM students;



-- ============================================================
-- INNER JOIN
-- ============================================================
-- Combines rows from both tables ONLY when there is a match
-- in the join condition (s.class_id = c.class_id).
--
-- How to read this query:
--   1. SELECT s.name, c.class_name
--        -> We only want two columns: student name and class name
--   2. FROM students s
--        -> Start from the students table, give it alias 's'
--   3. INNER JOIN classes c
--        -> Join with the classes table, give it alias 'c'
--   4. ON s.class_id = c.class_id
--        -> Match each student's class_id with the class's class_id
--
-- Important:
--   - Rows with no match in the other table are EXCLUDED.
--   - Neha has class_id = NULL, so she has no match -> excluded.
--   - Class 'Java' (103) has no students -> excluded.
--
-- Expected result:
--   Rahul  -> JavaScript
--   Anjali -> Python
--   Aman   -> JavaScript
SELECT s.name, c.class_name
FROM students s
INNER JOIN classes c
ON s.class_id = c.class_id;



-- ============================================================
-- LEFT JOIN (LEFT OUTER JOIN)
-- ============================================================
-- Returns ALL rows from the LEFT table (students), plus any
-- matching rows from the RIGHT table (classes).
-- If a student has no matching class, the class_name will be NULL.
--
-- In this case:
--   - Rahul  (101) -> JavaScript
--   - Anjali (102) -> Python
--   - Aman   (101) -> JavaScript
--   - Neha   (NULL) -> NULL  <-- INCLUDED because she's in the LEFT table
SELECT s.name, c.class_name
FROM students s
LEFT JOIN classes c
ON s.class_id = c.class_id;



-- ============================================================
-- RIGHT JOIN (RIGHT OUTER JOIN)
-- ============================================================
-- Returns ALL rows from the RIGHT table (classes), plus any
-- matching rows from the LEFT table (students).
-- If a class has no matching student, the student name will be NULL.
--
-- In this case:
--   - JavaScript (101) -> Rahul, Aman   (2 matches)
--   - Python     (102) -> Anjali        (1 match)
--   - Java       (103) -> NULL          <-- INCLUDED because it's in the RIGHT table
SELECT s.name, c.class_name
FROM students s
RIGHT JOIN classes c
ON s.class_id = c.class_id;



-- ============================================================
-- CROSS JOIN (Cartesian Product)
-- ============================================================
-- A CROSS JOIN returns EVERY possible combination of rows from
-- both tables — there is NO join condition (no ON clause).
--
-- Row count = (rows in students) × (rows in classes)
--            = 4 students × 3 classes = 12 rows
--
-- NOTE: Every student is paired with every class — even though
-- the pairing makes no real-world sense (e.g., Rahul → Java).
--
-- Expected output: 12 rows (4 students × 3 classes)
SELECT s.name, c.class_name
FROM students s
CROSS JOIN classes c;



-- SELF JOIN (a table joined to itself)
-- ============================================================
-- A self join is used when rows in a table relate to OTHER rows
-- in the SAME table. Here, each employee has a manager_id that
-- points to another employee's employee_id.
--
-- The trick: we pretend the single table is TWO tables by giving
-- it two aliases:
--   e = the "employee" side  (the person we're listing)
--   m = the "manager" side   (the person they report to)
--
-- Join condition: e.manager_id = m.employee_id
--   -> "match this employee's manager_id to the manager's employee_id"
--
-- Why LEFT JOIN instead of INNER JOIN?
--   Rahul (employee_id = 1) has manager_id = NULL — he has NO manager.
--   An INNER JOIN would EXCLUDE Rahul because there's no match.
--   A LEFT JOIN keeps Rahul and shows his manager as NULL.
CREATE TABLE employees (
  employee_id INT PRIMARY KEY,
  name VARCHAR(50) NOT NULL,
  manager_id INT
);

ALTER TABLE employees
ADD CONSTRAINT fk_manager
FOREIGN KEY (manager_id)
REFERENCES employees(employee_id);

INSERT INTO employees (employee_id, name, manager_id) VALUES
(1, 'Rahul', NULL),      -- Top-level manager
(2, 'Anjali', 1),        -- Reports to Rahul
(3, 'Aman', 1),          -- Reports to Rahul
(4, 'Neha', 2);          -- Reports to Anjali


SELECT e.name AS employee, m.name AS manager
FROM employees e
LEFT JOIN employees m
ON e.manager_id = m.employee_id;



-- VIEW query
-- it's like storeing the query inside a variable and call the variable instead of write the repeted queries
-- it's not actually variable but you can relate it better with a variable
CREATE VIEW student_classes AS -- creating a view "student_classes"
SELECT s.name, c.class_name
FROM students s
INNER JOIN classes c
ON s.class_id = c.class_id;

-- Using the "student_classes" VIEW
SELECT * FROM student_classes;



-- HAVING query
-- NOTE: WHERE for filtering rows and HAVING for filtering GROUPS
-- WHERE after GROUP gives syntax error, use HAVING instead of WHERE for conditions
-- use WHERE before GROUP but cant use WHERE after GROUP thats syntax error
-- also Aggregate functions (COUNT, SUM, AVG, etc.) cannot be used with WHERE
SELECT class_id, COUNT(*) AS total_students
FROM students
GROUP BY class_id
HAVING COUNT(*) > 1;
