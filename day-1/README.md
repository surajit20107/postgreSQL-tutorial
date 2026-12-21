# SQL Notes — Day 1: Table Basics

This guide explains the SQL in `day-1.sql`. It covers how to create a table, add rows, read rows, change rows, and remove rows. Each section shows the query from the file and explains it in plain terms.

---

## 1. What is SQL?

SQL (Structured Query Language) is the language used to talk to relational databases. You write a **query** (a command), and the database carries it out.

Most day-to-day work uses four kinds of commands:

| Command        | Purpose                            | Simple memory aid     |
| -------------- | ---------------------------------- | --------------------- |
| `CREATE TABLE` | Define a new table and its columns | Build the empty sheet |
| `INSERT INTO`  | Add rows of data                   | Write new lines       |
| `SELECT`       | Read data                          | Look at the sheet     |
| `UPDATE`       | Change existing data               | Correct a line        |
| `DELETE`       | Remove rows                        | Cross out a line      |

A **table** is like a spreadsheet: it has named **columns** (fields) and stores data in **rows** (records).

---

## 2. Creating a table

```sql
CREATE TABLE IF NOT EXISTS students(
  id int,
  fname varchar(50),
  lname varchar(50),
  email varchar(50),
  class_name VARCHAR(50),
  marks INT
);
```

What this does:

- `CREATE TABLE students` — creates a table named `students`.
- `IF NOT EXISTS` — if a table with this name already exists, do nothing instead of showing an error. This makes the script safe to run more than once.
- Each line inside the parentheses defines one **column** in the format `column_name data_type`.

### Data types used here

| Type          | Meaning                     | Example value                |
| ------------- | --------------------------- | ---------------------------- |
| `INT`         | A whole number              | `97`, `10`                   |
| `VARCHAR(50)` | Text of up to 50 characters | `'John'`, `'john@email.com'` |

SQL keywords are not case-sensitive. `int`, `INT`, and `Int` mean the same thing. The table and column names in this script use lowercase, except `class_name`, which can stay as written.

> **Tip:** Text values must be inside single quotes (`'John'`). Numbers are not quoted (`97`).

---

## 3. Adding one row

```sql
INSERT INTO students (id, fname, lname, email, class_name, marks)
VALUES (50, 'Surajit', 'Jana', 'surajit@email.com', '10A', 97);
```

- `INSERT INTO students (...)` lists the columns you will fill.
- `VALUES (...)` gives one value for each column, in the **same order**.
- The first value `50` goes to `id`, `'Surajit'` goes to `fname`, and `97` goes to `marks`.

Always list the columns explicitly. This makes the query clear and prevents mistakes if the table changes later.

---

## 4. Adding many rows at once

```sql
INSERT INTO students (id, fname, lname, email, class_name, marks) VALUES
(1, 'John', 'Smith', 'john.smith@email.com', '10A', 85),
(2, 'Emma', 'Johnson', 'emma.johnson@email.com', '10A', 92),
...
(10, 'Isabella', 'Moore', 'isabella.moore@email.com', '10C', 84);
```

The pattern is the same as a single insert. You write `VALUES` once, then list each row inside parentheses. Separate rows with a comma, and end the statement with a semicolon `;`.

This is faster and easier to read than writing ten separate `INSERT` statements.

---

## 5. Reading data

```sql
SELECT * FROM students;
```

- `SELECT` asks for data.
- `*` means "all columns".
- `FROM students` says which table to read.

This returns every column of every row in the table.

You can also choose specific columns:

```sql
SELECT fname, lname, marks FROM students;
```

---

## 6. Filtering rows with `WHERE`

The `UPDATE` and `DELETE` queries below both use `WHERE`. `WHERE` is a condition. Only rows that match the condition are affected.

| Operator     | Meaning                    | Example               |
| ------------ | -------------------------- | --------------------- |
| `=`          | Equal to                   | `id = 8`              |
| `>`          | Greater than               | `marks > 80`          |
| `<`          | Less than                  | `marks < 70`          |
| `>=`, `<=`   | Greater/less than or equal | `marks >= 90`         |
| `<>` or `!=` | Not equal                  | `class_name <> '10A'` |

To filter when reading:

```sql
SELECT * FROM students WHERE class_name = '10B';
SELECT fname, marks FROM students WHERE marks >= 90;
```

---

## 7. Updating a row

```sql
UPDATE students SET marks = 90 WHERE email = 'james.wilson@email.com';
```

- `UPDATE students` picks the table.
- `SET marks = 90` gives the new value.
- `WHERE email = 'james.wilson@email.com'` limits the change to the matching row.

> **Important:** Without `WHERE`, `UPDATE` changes **every row** in the table. Always write the `WHERE` condition first and check it.

---

## 8. Deleting a row

```sql
DELETE FROM students WHERE id = 8;
```

- `DELETE FROM students` picks the table.
- `WHERE id = 8` removes only the row with `id` equal to 8.

> **Important:** Without `WHERE`, `DELETE` removes **all rows**. There is no undo, so confirm the condition before you run it.

---

## 9. Putting it together

A typical practice run, in order:

1. Create the `students` table.
2. Insert one row (id 50).
3. Insert ten more rows (ids 1–10).
4. Read all rows with `SELECT *`.
5. Update James Wilson's marks to 90.
6. Delete the row with id 8.

After step 6, the table has 10 rows: the ten inserted ids except id 8, plus id 50.

---

## 10. Common mistakes to avoid

| Mistake                                           | Result                       | Fix                                        |
| ------------------------------------------------- | ---------------------------- | ------------------------------------------ |
| Missing semicolon `;` at the end                  | Statement may not run        | End every statement with `;`               |
| Text without quotes (`John`)                      | Error or wrong value         | Use `'John'`                               |
| Wrong number of values in `VALUES`                | Error                        | Match the number of columns                |
| `UPDATE` or `DELETE` without `WHERE`              | All rows change or disappear | Add a `WHERE` condition                    |
| Re-running `CREATE TABLE` without `IF NOT EXISTS` | Table-exists error           | Keep `IF NOT EXISTS` or drop the old table |

---

## 11. Next practice ideas

Try these on the `students` table:

```sql
-- Show students in class 10A, best marks first
SELECT fname, lname, marks FROM students WHERE class_name = '10A' ORDER BY marks DESC;

-- Count all students
SELECT COUNT(*) FROM students;

-- Average marks per class
SELECT class_name, AVG(marks) AS avg_marks FROM students GROUP BY class_name;

-- Highest marks
SELECT MAX(marks) FROM students;
```

`ORDER BY`, `GROUP BY`, and functions like `COUNT` and `AVG` are good next topics after you are comfortable with the basics above.
