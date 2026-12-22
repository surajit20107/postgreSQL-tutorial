<div align="center">

# 🗄️ SQL Notes — Day 1: Table Basics

**A beginner-friendly, hands-on guide to SQL using `day-1.sql`**

![Level](https://img.shields.io/badge/Level-Beginner-2ea44f?style=for-the-badge)
![Topic](https://img.shields.io/badge/Topic-CRUD%20Basics-00758f?style=for-the-badge)
![Day](https://img.shields.io/badge/Day-1-8a2be2?style=for-the-badge)

</div>

---

## 📑 Table of Contents

1. [What You Will Learn](#1-what-you-will-learn)
2. [What is SQL?](#2-what-is-sql)
3. [How to Run the Code](#3-how-to-run-the-code)
4. [Creating a Table](#4-creating-a-table--create-table)
5. [Adding One Row](#5-adding-one-row--insert-into)
6. [Adding Many Rows](#6-adding-many-rows--multi-row-insert)
7. [Reading Data](#7-reading-data--select)
8. [Filtering Rows](#8-filtering-rows--where)
9. [Updating a Row](#9-updating-a-row--update)
10. [Deleting a Row](#10-deleting-a-row--delete)
11. [Full Walkthrough](#11-full-walkthrough)
12. [Common Mistakes](#12-common-mistakes)
13. [Practice Exercises](#13-practice-exercises)
14. [Next Steps](#14-next-steps)

---

## 1. What You Will Learn

After this guide you will be able to:

- ✅ Create a table and choose column types
- ✅ Add one row or many rows to a table
- ✅ Read all data or selected columns
- ✅ Filter rows with conditions
- ✅ Change existing data safely
- ✅ Remove rows safely

Every section uses the real queries from `day-1.sql`. You will see the code, what each keyword does, and the result you should expect.

---

## 2. What is SQL?

**SQL** (Structured Query Language) is the language used to talk to relational databases. You write a **query** (a command), and the database carries it out.

A **table** is like a spreadsheet:

- A **column** is a field, such as `email` or `marks`.
- A **row** is one record, such as one student.

```
students table
┌────┬─────────┬─────────┬───────────────────────┬────────────┬───────┐
│ id │ fname   │ lname   │ email                 │ class_name │ marks │
├────┼─────────┼─────────┼───────────────────────┼────────────┼───────┤
│ 1  │ John    │ Smith   │ john.smith@email.com  │ 10A        │ 85    │
│ 2  │ Emma    │ Johnson │ emma.johnson@email.com│ 10A        │ 92    │
└────┴─────────┴─────────┴───────────────────────┴────────────┴───────┘
         ▲ one row = one student
```

Most daily work uses these commands:

| Command        | Purpose              | Memory aid            |
| -------------- | -------------------- | --------------------- |
| `CREATE TABLE` | Define a new table   | Build the empty sheet |
| `INSERT INTO`  | Add rows of data     | Write new lines       |
| `SELECT`       | Read data            | Look at the sheet     |
| `UPDATE`       | Change existing data | Correct a line        |
| `DELETE`       | Remove rows          | Cross out a line      |

These four data actions are often called **CRUD**: **C**reate, **R**ead, **U**pdate, **D**elete.

---

## 3. How to Run the Code

You have two options.

### Option A: Run in PostgreSQL (recommended)

**1. Install PostgreSQL** and open a terminal.

**2. Create a database:**

```bash
createdb sql_day1
```

**3. Open the database:**

```bash
psql -d sql_day1
```

**4. Run the script file:**

```bash
psql -d sql_day1 -f day-1.sql
```

**5. Or paste the code yourself** into the `psql` prompt, one block at a time, and press Enter after each statement.

### Option B: Run online (no install)

1. Open [https://www.db-fiddle.com](https://www.db-fiddle.com) or [https://sqliteonline.com](https://sqliteonline.com).
2. Choose **PostgreSQL** as the database.
3. Paste the code into the query editor.
4. Click **Run**.
5. Run each statement one at a time to see the result.

> **Tip:** Run the statements in the same order as `day-1.sql`. Later statements depend on the table and rows from earlier ones.

---

## 4. Creating a Table — `CREATE TABLE`

### The code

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

### Line by line

| Part                    | What it does                                                        |
| ----------------------- | ------------------------------------------------------------------- |
| `CREATE TABLE students` | Creates a table named `students`                                    |
| `IF NOT EXISTS`         | If the table already exists, do nothing instead of showing an error |
| `id int`                | Column `id` holds whole numbers                                     |
| `fname varchar(50)`     | Column `fname` holds text of up to 50 characters                    |
| `...`                   | Each line defines one column as `name type`                         |
| `;`                     | Ends the statement                                                  |

### Data types used here

| Type          | Meaning                  | Example value                |
| ------------- | ------------------------ | ---------------------------- |
| `INT`         | Whole number             | `97`, `10`                   |
| `VARCHAR(50)` | Text up to 50 characters | `'John'`, `'john@email.com'` |

### Good to know

- SQL keywords are **not case-sensitive**. `int`, `INT`, and `Int` mean the same thing.
- Column names in this script are lowercase, except `class_name`, which can stay as written.
- Text values must be inside single quotes (`'John'`). Numbers are not quoted (`97`).

### Expected result

A new table named `students` with 6 columns and 0 rows. You can check it:

```sql
SELECT * FROM students;   -- (0 rows)
```

---

## 5. Adding One Row — `INSERT INTO`

### The code

```sql
INSERT INTO students (id, fname, lname, email, class_name, marks)
VALUES (50, 'Surajit', 'Jana', 'surajit@email.com', '10A', 97);
```

### Syntax pattern

```sql
INSERT INTO table_name (column1, column2, ...)
VALUES (value1, value2, ...);
```

### Line by line

- `INSERT INTO students (...)` — lists the columns you will fill.
- `VALUES (...)` — gives one value for each column, in the **same order**.
- `50` → `id`, `'Surajit'` → `fname`, `'Jana'` → `lname`, `'surajit@email.com'` → `email`, `'10A'` → `class_name`, `97` → `marks`.

### Good to know

Always list the columns explicitly. This makes the query clear and prevents mistakes if the table changes later.

### Expected result

| id  | fname   | lname | email             | class_name | marks |
| --- | ------- | ----- | ----------------- | ---------- | ----- |
| 50  | Surajit | Jana  | surajit@email.com | 10A        | 97    |

### Try it

```sql
INSERT INTO students (id, fname, lname, email, class_name, marks)
VALUES (51, 'Mia', 'Clark', 'mia.clark@email.com', '10B', 88);
```

---

## 6. Adding Many Rows — Multi-Row `INSERT`

### The code

```sql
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
```

### How it works

- You write `VALUES` **once**.
- Each row is inside its own parentheses `(...)`.
- Separate rows with a comma `,`.
- End the last row with a semicolon `;`.

This is faster and easier to read than writing ten separate `INSERT` statements.

### Expected result

The table now has 11 rows: the row with id `50` and the ten rows with ids `1` to `10`.

---

## 7. Reading Data — `SELECT`

### The code

```sql
SELECT * FROM students;
```

### Line by line

| Part            | What it does             |
| --------------- | ------------------------ |
| `SELECT`        | Asks for data            |
| `*`             | Means "all columns"      |
| `FROM students` | Says which table to read |

### Expected result (11 rows)

| id  | fname    | lname    | email                      | class_name | marks |
| --- | -------- | -------- | -------------------------- | ---------- | ----- |
| 50  | Surajit  | Jana     | surajit@email.com          | 10A        | 97    |
| 1   | John     | Smith    | john.smith@email.com       | 10A        | 85    |
| 2   | Emma     | Johnson  | emma.johnson@email.com     | 10A        | 92    |
| 3   | Michael  | Brown    | michael.brown@email.com    | 10B        | 78    |
| 4   | Sophia   | Davis    | sophia.davis@email.com     | 10B        | 88    |
| 5   | James    | Wilson   | james.wilson@email.com     | 10A        | 95    |
| 6   | Olivia   | Martinez | olivia.martinez@email.com  | 10C        | 73    |
| 7   | William  | Anderson | william.anderson@email.com | 10C        | 81    |
| 8   | Ava      | Taylor   | ava.taylor@email.com       | 10B        | 90    |
| 9   | Daniel   | Thomas   | daniel.thomas@email.com    | 10A        | 67    |
| 10  | Isabella | Moore    | isabella.moore@email.com   | 10C        | 84    |

### Choose specific columns

Replace `*` with the column names you want:

```sql
SELECT fname, lname, marks FROM students;
```

Result:

| fname   | lname | marks |
| ------- | ----- | ----- |
| Surajit | Jana  | 97    |
| John    | Smith | 85    |
| ...     | ...   | ...   |

---

## 8. Filtering Rows — `WHERE`

The `UPDATE` and `DELETE` queries below both use `WHERE`. `WHERE` is a **condition**. Only rows that match the condition are affected.

### Common operators

| Operator     | Meaning               | Example               |
| ------------ | --------------------- | --------------------- |
| `=`          | Equal to              | `id = 8`              |
| `>`          | Greater than          | `marks > 80`          |
| `<`          | Less than             | `marks < 70`          |
| `>=`         | Greater than or equal | `marks >= 90`         |
| `<=`         | Less than or equal    | `marks <= 75`         |
| `<>` or `!=` | Not equal             | `class_name <> '10A'` |

### Filter while reading

```sql
SELECT * FROM students WHERE class_name = '10B';
```

Result:

| id  | fname   | lname  | email                   | class_name | marks |
| --- | ------- | ------ | ----------------------- | ---------- | ----- |
| 3   | Michael | Brown  | michael.brown@email.com | 10B        | 78    |
| 4   | Sophia  | Davis  | sophia.davis@email.com  | 10B        | 88    |
| 8   | Ava     | Taylor | ava.taylor@email.com    | 10B        | 90    |

```sql
SELECT fname, marks FROM students WHERE marks >= 90;
```

Result:

| fname   | marks |
| ------- | ----- |
| Surajit | 97    |
| Emma    | 92    |
| James   | 95    |
| Ava     | 90    |

### Combine conditions

Use `AND` when **both** conditions must be true, and `OR` when **one** is enough:

```sql
SELECT fname, marks FROM students WHERE class_name = '10A' AND marks >= 90;
```

---

## 9. Updating a Row — `UPDATE`

### The code

```sql
UPDATE students SET marks = 90 WHERE email = 'james.wilson@email.com';
```

### Syntax pattern

```sql
UPDATE table_name
SET column = new_value
WHERE condition;
```

### Line by line

- `UPDATE students` — picks the table.
- `SET marks = 90` — gives the new value.
- `WHERE email = 'james.wilson@email.com'` — limits the change to the matching row.

### Expected result

James Wilson's marks change from `95` to `90`:

| id  | fname | lname  | class_name | marks |
| --- | ----- | ------ | ---------- | ----- |
| 5   | James | Wilson | 10A        | 90 ✅ |

> **⚠️ Important:** Without `WHERE`, `UPDATE` changes **every row** in the table. Always write the `WHERE` condition first and check it.

### Try it: update more than one column

```sql
UPDATE students
SET class_name = '10B', marks = 91
WHERE id = 9;
```

---

## 10. Deleting a Row — `DELETE`

### The code

```sql
DELETE FROM students WHERE id = 8;
```

### Syntax pattern

```sql
DELETE FROM table_name
WHERE condition;
```

### Line by line

- `DELETE FROM students` — picks the table.
- `WHERE id = 8` — removes only the row with `id` equal to 8.

### Expected result

The row for Ava Taylor (id `8`) is removed. The table now has 10 rows.

> **⚠️ Important:** Without `WHERE`, `DELETE` removes **all rows**. There is no undo, so confirm the condition before you run it.

---

## 11. Full Walkthrough

Here is the full learning path of `day-1.sql`, in order:

```
┌──────────────────┐
│  CREATE TABLE    │  Build the empty students table
└────────┬─────────┘
         ▼
┌──────────────────┐
│  INSERT (1 row)  │  Add Surajit Jana, id = 50
└────────┬─────────┘
         ▼
┌──────────────────┐
│  INSERT (10 rows)│  Add ids 1 to 10
└────────┬─────────┘
         ▼
┌──────────────────┐
│  SELECT *        │  Read all 11 rows
└────────┬─────────┘
         ▼
┌──────────────────┐
│  UPDATE ... WHERE│  James Wilson marks 95 → 90
└────────┬─────────┘
         ▼
┌──────────────────┐
│  DELETE ... WHERE│  Remove id 8 (Ava Taylor)
└────────┬─────────┘
         ▼
   10 rows remain
```

Final table after the whole script:

| id  | fname    | lname    | email                      | class_name | marks |
| --- | -------- | -------- | -------------------------- | ---------- | ----- |
| 50  | Surajit  | Jana     | surajit@email.com          | 10A        | 97    |
| 1   | John     | Smith    | john.smith@email.com       | 10A        | 85    |
| 2   | Emma     | Johnson  | emma.johnson@email.com     | 10A        | 92    |
| 3   | Michael  | Brown    | michael.brown@email.com    | 10B        | 78    |
| 4   | Sophia   | Davis    | sophia.davis@email.com     | 10B        | 88    |
| 5   | James    | Wilson   | james.wilson@email.com     | 10A        | 90    |
| 6   | Olivia   | Martinez | olivia.martinez@email.com  | 10C        | 73    |
| 7   | William  | Anderson | william.anderson@email.com | 10C        | 81    |
| 9   | Daniel   | Thomas   | daniel.thomas@email.com    | 10A        | 67    |
| 10  | Isabella | Moore    | isabella.moore@email.com   | 10C        | 84    |

Check it with:

```sql
SELECT * FROM students;          -- 10 rows
SELECT * FROM students WHERE id = 8;   -- 0 rows
SELECT * FROM students WHERE id = 5;   -- marks = 90
```

---

## 12. Common Mistakes

| Mistake                                           | Result                       | Fix                                        |
| ------------------------------------------------- | ---------------------------- | ------------------------------------------ |
| Missing semicolon `;` at the end                  | Statement may not run        | End every statement with `;`               |
| Text without quotes (`John`)                      | Error or wrong value         | Use `'John'`                               |
| Wrong number of values in `VALUES`                | Error                        | Match the number of columns                |
| `UPDATE` or `DELETE` without `WHERE`              | All rows change or disappear | Add a `WHERE` condition                    |
| Re-running `CREATE TABLE` without `IF NOT EXISTS` | Table-exists error           | Keep `IF NOT EXISTS` or drop the old table |
| Running `SELECT` before `INSERT`                  | Empty result                 | Insert data first                          |
| Column name typo (`mark` instead of `marks`)      | Column-not-found error       | Copy names exactly from the table          |

---

## 13. Practice Exercises

Try these on the `students` table. Each uses the data from `day-1.sql`.

### Exercise 1 — Class 10A, best marks first

```sql
SELECT fname, lname, marks
FROM students
WHERE class_name = '10A'
ORDER BY marks DESC;
```

`ORDER BY` sorts rows. `DESC` means highest first.

| fname   | lname   | marks |
| ------- | ------- | ----- |
| Surajit | Jana    | 97    |
| Emma    | Johnson | 92    |
| James   | Wilson  | 90    |
| John    | Smith   | 85    |
| Daniel  | Thomas  | 67    |

### Exercise 2 — Count all students

```sql
SELECT COUNT(*) FROM students;
```

Result: `10`. `COUNT(*)` counts rows.

### Exercise 3 — Average marks per class

```sql
SELECT class_name, AVG(marks) AS avg_marks
FROM students
GROUP BY class_name;
```

`GROUP BY` makes one group per class. `AVG` gives the average. `AS` renames the result column.

| class_name | avg_marks  |
| ---------- | ---------- |
| 10A        | 86.2000... |
| 10B        | 83.0000... |
| 10C        | 79.3333... |

### Exercise 4 — Highest marks

```sql
SELECT MAX(marks) FROM students;
```

Result: `97`.

### Exercise 5 — Students with marks between 80 and 90

<details>
<summary>Show answer</summary>

```sql
SELECT fname, lname, marks
FROM students
WHERE marks BETWEEN 80 AND 90;
```

`BETWEEN` includes both ends (80 and 90).

</details>

---

## 14. Next Steps

You now know the core SQL commands. Good topics to learn next:

- `ORDER BY` — sort results
- `LIMIT` — return only the first N rows
- `GROUP BY` with `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`
- `NULL` values and `IS NULL`
- Primary keys and `NOT NULL` rules
- Joins — combine two tables with `INNER JOIN`

> **Continue to Day 2:** `employee-management/README.md` shows the same SQL ideas in a real API project with PostgreSQL, Express, and Node.js.
