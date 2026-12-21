-- Create table
CREATE TABLE IF NOT EXISTS students(
  id int,
  fname varchar(50),
  lname varchar(50),
  email varchar(50),
  class_name VARCHAR(50),
  marks INT
);

-- Insert data into table
INSERT INTO students (id, fname, lname, email, class_name, marks)
VALUES (50, 'Surajit', 'Jana', 'surajit@email.com', '10A', 97);

-- Insert bulk data into table
INSERT INTO students (id, fname, lname, email, class_name, marks) VALUES
(1, 'John', 'Smith', 'john.smith@email.com', '10A', 85),
(2, 'Emma', 'Johnson', 'emma.johnson@email.com', '10A', 92),
(3, 'Michael', 'Brown', 'michael.brown@email.com', '10B', 78),
(4, 'Sophia', 'Davis', 'sophia.davis@email.com', '10B', 88),
(5, 'James', 'Wilson', 'james.wilson@email.com', '10A', 95),
(6, 'Olivia', 'Martinez', 'olivia.martinez@email.com', '10C', 73),
(7, 'William', 'Anderson', 'william.anderson@email.com', '10C', 81),
(8, 'Ava', 'Taylor', 'ava.taylor@email.com', '10B', 90),
(9, 'Daniel', 'Thomas', 'daniel.thomas@email.com', '10A', 67),
(10, 'Isabella', 'Moore', 'isabella.moore@email.com', '10C', 84);

-- Get all rows
SELECT * FROM students;

-- Update query
UPDATE students SET marks = 90 WHERE email ='james.wilson@email.com';

-- Delete query
DELETE FROM students WHERE id = 8;
