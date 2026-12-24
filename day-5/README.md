# 🗄️ SQL Notes — Day 5: `JOIN`s, Views, and `HAVING`

**A beginner-friendly, hands-on guide to combining tables in PostgreSQL using `day-5.sql`**

![Level](https://img.shields.io/badge/Level-Beginner-2ea44f?style=for-the-badge)
![Topic](https://img.shields.io/badge/Topic-JOINs%20%26%20Views-00758f?style=for-the-badge)
![Day](https://img.shields.io/badge/Day-5-8a2be2?style=for-the-badge)

Day 4 showed how **foreign keys store** a link between two tables. Day 5 shows
how to **read** across that link. The tool is a `JOIN`.

The file also covers two more tools:

1. **`JOIN`s** — combine rows from two tables. There are five kinds in this file:
   `INNER`, `LEFT`, `RIGHT`, `CROSS`, and a **self join**.
2. **`VIEW`** — save a query under a name, then use the name like a table.
3. **`HAVING`** — filter **groups** after `GROUP BY` (where `WHERE` cannot work).

`day-5.sql` builds a small **school** database:

| Table       | Columns                                  | Rows | What it holds              |
| ----------- | ---------------------------------------- | ---- | -------------------------- |
| `classes`   | `class_id` (PK), `class_name`            | 3    | The three classes          |
| `students`  | `student_id` (PK), `name`, `class_id`    | 4    | The four students          |
| `employees` | `employee_id` (PK), `name`, `manager_id` | 4    | Staff and who manages them |

The data is chosen on purpose so every join type gives a **different** result:

| Student | `class_id` | Class match  |
| ------- | ---------- | ------------ |
| Rahul   | `101`      | JavaScript   |
| Anjali  | `102`      | Python       |
| Aman    | `101`      | JavaScript   |
| Neha    | `NULL`     | **no class** |

| Class      | `class_id` | Students        |
| ---------- | ---------- | --------------- |
| JavaScript | `101`      | Rahul, Aman     |
| Python     | `102`      | Anjali          |
| Java       | `103`      | **no students** |

That one `NULL` (Neha) and one empty class (Java) let you see the exact
difference between `INNER`, `LEFT`, and `RIGHT` joins.

---

## 📑 Table of Contents

1. [What You Will Learn](#1-what-you-will-learn)
2. [What is a `JOIN`?](#2-what-is-a-join)
3. [How to Run the Code](#3-how-to-run-the-code)
4. [The Whole Schema at a Glance](#4-the-whole-schema-at-a-glance)
5. [Preparing the Data](#5-preparing-the-data)
6. [`INNER JOIN`](#6-inner-join)
7. [`LEFT JOIN`](#7-left-join)
8. [`RIGHT JOIN`](#8-right-join)
9. [`CROSS JOIN`](#9-cross-join)
10. [Self Join](#10-self-join)
11. [All Join Types Together](#11-all-join-types-together)
12. [Views (`CREATE VIEW`)](#12-views-create-view)
13. [`HAVING` and `WHERE`](#13-having-and-where)
14. [Full Walkthrough](#14-full-walkthrough)
15. [Common Mistakes](#15-common-mistakes)
16. [Practice Exercises](#16-practice-exercises)
17. [Answers](#17-answers)
18. [Quick Summary](#18-quick-summary)

---

## 1. What You Will Learn

After this guide you will be able to:

- ✅ Explain what a `JOIN` does and why we need it
- ✅ Read a join query step by step (table aliases, `ON` condition)
- ✅ Use `INNER JOIN` to get **only matching** rows
- ✅ Use `LEFT JOIN` to keep **all rows from the left** table
- ✅ Use `RIGHT JOIN` to keep **all rows from the right** table
- ✅ Use `CROSS JOIN` when there is **no** join condition
- ✅ Use a **self join** to link rows inside one table (employee → manager)
- ✅ Choose the right join for a question
- ✅ Create and query a `VIEW`
- ✅ Use `HAVING` to filter groups, and know when to use `WHERE` instead
- ✅ Predict the result and the row count of a join before you run it

---

## 2. What is a `JOIN`?

A `JOIN` reads rows from **two** tables and puts matching rows side by side in
one result.

The two tables stay separate. The `JOIN` does not change them. It only builds
a **temporary result** from them.

```
classes                           students
┌──────────┬────────────┐        ┌────────────┬────────┬──────────┐
│ class_id │ class_name │        │ student_id │ name   │ class_id │
├──────────┼────────────┤        ├────────────┼────────┼──────────┤
│ 101      │ JavaScript │◄───────┤ 1          │ Rahul  │ 101      │
│ 102      │ Python     │◄───────┤ 2          │ Anjali │ 102      │
│ 103      │ Java       │        ├────────────┼────────┼──────────┤
└──────────┴────────────┘        │ 3          │ Aman   │ 101      │
                                 │ 4          │ Neha   │ NULL     │
                                 └────────────┴────────┴──────────┘
```

### The key words

| Word            | Meaning                                                                      |
| --------------- | ---------------------------------------------------------------------------- |
| **Join key**    | The pair of columns that must match: `students.class_id = classes.class_id`. |
| **`ON`**        | The condition that says **how** the rows match.                              |
| **Alias**       | A short name for a table in the query: `students s` → use `s`.               |
| **Left table**  | The table written first, after `FROM`.                                       |
| **Right table** | The table written after `JOIN`.                                              |
| **Match**       | A row from the left has a row on the right with the same join-key value.     |

> **💡 Tip:** Always read a join **bottom to top**:
>
> 1. Whose rows do we start with? (`FROM students s`)
> 2. Which table do we add? (`JOIN classes c`)
> 3. What links them? (`ON s.class_id = c.class_id`)
> 4. What columns do we want to see? (`SELECT s.name, c.class_name`)

### Why not just select both tables?

If you need a student's name and the class **name**, the name is in one table
and the class name is in a different table. Neither table has both values. A
join brings them into one row so you can read them together.

---

## 3. How to Run the Code

### Option A: Run in PostgreSQL (recommended)

`day-5.sql` starts with the database creation line **commented out**
(`-- CREATE DATABASE school;`). Create the database yourself first:

```bash
createdb school
psql -d school -f day-5.sql
```

Or open the database, then paste the statements one block at a time:

```bash
psql -d school
```

> **Tip:** Run the blocks from top to bottom. The join queries need the tables
> and the inserted rows from the top of the file.

### Option B: Run online (no install)

Pick one free cloud PostgreSQL service and open its SQL editor:

| Service                          | How to start                                                                                   |
| -------------------------------- | ---------------------------------------------------------------------------------------------- |
| [Neon](https://neon.com)         | Sign up, create a project, open the **SQL Editor**.                                            |
| [Supabase](https://supabase.com) | Sign up, create a project, open the **SQL Editor**.                                            |
| [Aiven](https://aiven.io)        | Sign up, create a free PostgreSQL service, then use the **Query** tool or connect with `psql`. |

Then paste the code from `day-5.sql` and run one statement at a time.

> **Note:** The script is **not idempotent**. A second run fails with "already
> exists" errors. Start again with a fresh database, or drop the objects first.

### Reset the objects (if you want to start again)

```sql
DROP VIEW IF EXISTS student_classes;
DROP TABLE IF EXISTS employees, students, classes;
```

> **⚠️ Warning:** The `employees` table has a **self-referencing foreign key**.
> Drop the view first, then the tables together in one `DROP TABLE` statement
> (as shown above). If you drop `employees` alone before `student_classes`
> exists, that is fine. If any other table points to it, use `CASCADE`.

---

## 4. The Whole Schema at a Glance

```mermaid
erDiagram
    classes ||--o{ students : "has many"
    employees ||--o{ employees : "manages"

    classes {
        INT class_id PK
        VARCHAR class_name
    }
    students {
        INT student_id PK
        VARCHAR name
        INT class_id "no FK in file"
    }
    employees {
        INT employee_id PK
        VARCHAR name
        INT manager_id FK
    }
```

### Read the lines

| Symbol | Meaning      |
| ------ | ------------ | --- | ----------- |
| `      |              | `   | exactly one |
| `o{`   | zero or many |

- `classes ||--o{ students` → one class has **zero or many** students. This is
  a one-to-many relationship (Day 4, Part 2).
- `employees ||--o{ employees` → one employee (a manager) can have **zero or
  many** employees who report to them. This is a **self join** relationship.

### Tables and columns

```mermaid
erDiagram
    classes {
        INT class_id PK
        VARCHAR class_name "NOT NULL"
    }
    students {
        INT student_id PK
        VARCHAR name "NOT NULL"
        INT class_id
    }
    employees {
        INT employee_id PK
        VARCHAR name "NOT NULL"
        INT manager_id FK
    }
```

### Schema notes

- `class_id` and `student_id` are plain `INT` primary keys. The file gives them
  the numbers `101, 102, 103` and `1, 2, 3, 4` by hand. There is no `SERIAL`.
- `students.class_id` has **no `FOREIGN KEY`** rule in `day-5.sql`. It is only
  used as a join column. The data is correct, so the join still works. In a
  real design you would add a foreign key.
- `employees.manager_id` **does** have a foreign key. It points back to
  `employees.employee_id` in the **same** table. That is what makes the self
  join possible and safe.
- A `VIEW` named `student_classes` is created at the end. It stores the
  `INNER JOIN` query from Section 6.

### Row counts after the inserts

| Table                    | Rows |
| ------------------------ | ---- |
| `classes`                | 3    |
| `students`               | 4    |
| `employees`              | 4    |
| `student_classes` (view) | 3    |

---

## 5. Preparing the Data

### Create the tables

```sql
-- Create classes table
CREATE TABLE classes (
  class_id INT PRIMARY KEY,
  class_name VARCHAR(50) NOT NULL
);

-- Create students table
CREATE TABLE students (
  student_id INT PRIMARY KEY,
  name VARCHAR(50) NOT NULL,
  class_id INT
);
```

- `class_id` is the primary key of `classes`. It is the value students point
  to.
- `students.class_id` allows `NULL`. Neha uses that `NULL` to show "no class".
  If it were `NOT NULL`, Neha could not exist without a class.
- `name` is `NOT NULL` in both tables. A row must have a name.

### Insert the rows

```sql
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
```

### Read the data

```sql
SELECT * FROM classes;
SELECT * FROM students;
```

**`classes`**

| class_id | class_name |
| -------- | ---------- |
| 101      | JavaScript |
| 102      | Python     |
| 103      | Java       |

**`students`**

| student_id | name   | class_id |
| ---------- | ------ | -------- |
| 1          | Rahul  | 101      |
| 2          | Anjali | 102      |
| 3          | Aman   | 101      |
| 4          | Neha   | NULL     |

---

## 6. `INNER JOIN`

### The idea

`INNER JOIN` keeps **only** the rows that **match** on both sides. If a row has
no partner in the other table, it **disappears** from the result.

### The query

```sql
SELECT s.name, c.class_name
FROM students s
INNER JOIN classes c
ON s.class_id = c.class_id;
```

### How to read it, line by line

| Line                          | Meaning                                                           |
| ----------------------------- | ----------------------------------------------------------------- |
| `SELECT s.name, c.class_name` | Show two columns: student name and class name.                    |
| `FROM students s`             | Start from `students`, give it the alias `s`. The **left** table. |
| `INNER JOIN classes c`        | Add `classes`, give it the alias `c`. The **right** table.        |
| `ON s.class_id = c.class_id`  | Match each student's `class_id` to a class with the same id.      |
| `;`                           | End of the query.                                                 |

`JOIN` alone (without `INNER`) means the same thing as `INNER JOIN`.

### Step-by-step trace

| Student row | Its `class_id` | Match in `classes`?         | Kept? |
| ----------- | -------------- | --------------------------- | ----- |
| Rahul       | 101            | Yes → JavaScript (101)      | ✅    |
| Anjali      | 102            | Yes → Python (102)          | ✅    |
| Aman        | 101            | Yes → JavaScript (101)      | ✅    |
| Neha        | `NULL`         | No → `NULL` matches nothing | ❌    |

Also, the class **Java (103)** never appears, because no student has
`class_id = 103`.

> **Why does `NULL` not match?** In SQL, `NULL = 101` is **not true** and
> **not false** — it is `NULL` ("unknown"). An `INNER JOIN` keeps a row only
> when the `ON` condition is **true**. So a `NULL` key is never a match.

### The result

| name   | class_name |
| ------ | ---------- |
| Rahul  | JavaScript |
| Anjali | Python     |
| Aman   | JavaScript |

**Row count: 3.** (4 students in, 1 removed because it did not match.)

> **⚠️ Note:** Without `ORDER BY`, the database can return the rows in any
> order. The rows above are the expected set, not a fixed order.

### When to use `INNER JOIN`

- You need **complete** pairs only — both sides must exist.
- You do not care about rows with no match.
- Example: "Show every student **with** their class name." Neha has no class,
  so she is not part of the answer.

---

## 7. `LEFT JOIN`

### The idea

`LEFT JOIN` keeps **all rows from the left table**, plus the matching rows from
the right table. If a left row has no match, the right columns show `NULL`.

### The query

```sql
SELECT s.name, c.class_name
FROM students s
LEFT JOIN classes c
ON s.class_id = c.class_id;
```

`LEFT JOIN` is the short name for `LEFT OUTER JOIN`. The word `OUTER` is
optional.

### Step-by-step trace

| Student row | Match in `classes`?    | `c.class_name` | Kept? |
| ----------- | ---------------------- | -------------- | ----- |
| Rahul       | Yes → JavaScript (101) | JavaScript     | ✅    |
| Anjali      | Yes → Python (102)     | Python         | ✅    |
| Aman        | Yes → JavaScript (101) | JavaScript     | ✅    |
| Neha        | No                     | **`NULL`**     | ✅    |

Neha stays because she is in the **left** table (`students`). Her missing class
name is shown as `NULL`. The class **Java (103)** still does not appear, because
it is not in `classes` **and** has no student — the left side has no row for it.

### The result

| name   | class_name |
| ------ | ---------- |
| Rahul  | JavaScript |
| Anjali | Python     |
| Aman   | JavaScript |
| Neha   | `NULL`     |

**Row count: 4.** (Every student appears exactly once.)

### When to use `LEFT JOIN`

- You must keep **every** row from the first table.
- Some rows may have no partner.
- Example: "List every student and their class. Show students with no class
  too." The answer must include Neha.

> **💡 Tip:** In a `LEFT JOIN`, the **left** table is always the one in `FROM`.
> If you want every **class** with its students (including empty classes), put
> `classes` first and use `LEFT JOIN`, or use `RIGHT JOIN` as in the next
> section.

---

## 8. `RIGHT JOIN`

### The idea

`RIGHT JOIN` keeps **all rows from the right table**, plus the matching rows
from the left table. If a right row has no match, the left columns show `NULL`.

### The query

```sql
SELECT s.name, c.class_name
FROM students s
RIGHT JOIN classes c
ON s.class_id = c.class_id;
```

`RIGHT JOIN` is the short name for `RIGHT OUTER JOIN`.

### Step-by-step trace

| Class row        | Matches in `students` | `s.name`    | Kept? |
| ---------------- | --------------------- | ----------- | ----- |
| JavaScript (101) | Rahul, Aman           | Rahul, Aman | ✅    |
| Python (102)     | Anjali                | Anjali      | ✅    |
| Java (103)       | No student            | **`NULL`**  | ✅    |

Course rows that match more than one student appear more than once — **one
result row per pair**. JavaScript has two students, so it appears twice. Neha
is gone, because she is on the **left** side and has no match.

### The result

| name   | class_name |
| ------ | ---------- |
| Rahul  | JavaScript |
| Aman   | JavaScript |
| Anjali | Python     |
| `NULL` | Java       |

**Row count: 4.** (3 students with a class, + 1 empty class row.)

### When to use `RIGHT JOIN`

- You must keep **every** row from the second table.
- Example: "List every class and its students. Show classes with no students
  too." The answer must include Java.

> **💡 Tip:** Most people avoid `RIGHT JOIN`. You get the same result by
> swapping the tables and using `LEFT JOIN`:
>
> ```sql
> SELECT s.name, c.class_name
> FROM classes c
> LEFT JOIN students s
> ON s.class_id = c.class_id;
> ```
>
> `RIGHT JOIN` is worth knowing because you will see it in other people's code.

---

## 9. `CROSS JOIN`

### The idea

`CROSS JOIN` pairs **every** row from the left table with **every** row from
the right table. There is **no `ON` clause**, so there is **no match
condition**.

This is called the **Cartesian product** of the two tables.

### The query

```sql
SELECT s.name, c.class_name
FROM students s
CROSS JOIN classes c;
```

### Row count formula

```
result rows = rows in left table × rows in right table
            = 4 students        × 3 classes
            = 12 rows
```

### The result (all 12 rows)

| name   | class_name |
| ------ | ---------- |
| Rahul  | JavaScript |
| Rahul  | Python     |
| Rahul  | Java       |
| Anjali | JavaScript |
| Anjali | Python     |
| Anjali | Java       |
| Aman   | JavaScript |
| Aman   | Python     |
| Aman   | Java       |
| Neha   | JavaScript |
| Neha   | Python     |
| Neha   | Java       |

Notice that Rahul is paired with **Java**, even though in the real data he is
in JavaScript. A `CROSS JOIN` does not check whether the pairing makes sense.
It just makes every combination.

### When to use `CROSS JOIN`

- You really need **every combination** of two lists.
  - Example: create a calendar of every `student × class` pair so you can
    mark attendance for each one.
  - Example: pair every product with every size option.
- A join condition exists but you forgot the `ON` clause by mistake (see
  Section 15 — this is a common bug when the result looks too big).

> **⚠️ Warning:** `CROSS JOIN` grows fast. 100 rows × 100 rows = 10,000 rows.
> 1,000 × 1,000 = 1,000,000 rows. Check the row count first.

---

## 10. Self Join

### The idea

A **self join** joins a table **to itself**. You need it when rows in one table
point to **other rows in the same table**.

In `day-5.sql`, each employee has a `manager_id`. That value is another
employee's `employee_id`:

```
employees
┌─────────────┬────────┬────────────┐
│ employee_id │ name   │ manager_id │
├─────────────┼────────┼────────────┤
│ 1           │ Rahul  │ NULL       │  ← no manager (top level)
│ 2           │ Anjali │ 1          │  ← manager is Rahul (1)
│ 3           │ Aman   │ 1          │  ← manager is Rahul (1)
│ 4           │ Neha   │ 2          │  ← manager is Anjali (2)
└─────────────┴────────┴────────────┘
```

The same row can play **two roles**: Neha is an employee, **and** she is the
manager of nobody else in this data. Rahul is an employee **and** the manager
of Anjali and Aman.

### The trick: two aliases

You cannot write `employees.manager_id = employees.employee_id` and expect the
database to know which side is the manager. Both sides would be the same table.

So you give the **same table two names** (aliases):

- `e` = the **employee** side (the person we list)
- `m` = the **manager** side (the person they report to)

```sql
SELECT e.name AS employee, m.name AS manager
FROM employees e
LEFT JOIN employees m
ON e.manager_id = m.employee_id;
```

| Part                              | Meaning                                                        |
| --------------------------------- | -------------------------------------------------------------- |
| `FROM employees e`                | Treat the table as the "employees" side.                       |
| `LEFT JOIN employees m`           | Treat the **same** table as the "managers" side.               |
| `ON e.manager_id = m.employee_id` | Match this employee's manager id to the manager's employee id. |

### Create the table and the self-referencing key

```sql
CREATE TABLE employees (
  employee_id INT PRIMARY KEY,
  name VARCHAR(50) NOT NULL,
  manager_id INT
);

ALTER TABLE employees
ADD CONSTRAINT fk_manager
FOREIGN KEY (manager_id)
REFERENCES employees(employee_id);
```

- The `FOREIGN KEY` points from `manager_id` to `employee_id` **in the same
  table**.
- `manager_id` can be `NULL`, because Rahul (the top-level manager) has no
  manager. If it were `NOT NULL`, Rahul could not exist.
- The `ALTER TABLE` runs **after** `CREATE TABLE`. A table can point to itself
  only after it exists. Day 3 showed `ALTER TABLE` in detail.

### Insert the rows

```sql
INSERT INTO employees (employee_id, name, manager_id) VALUES
(1, 'Rahul', NULL),      -- Top-level manager
(2, 'Anjali', 1),        -- Reports to Rahul
(3, 'Aman', 1),          -- Reports to Rahul
(4, 'Neha', 2);          -- Reports to Anjali
```

### `LEFT JOIN` or `INNER JOIN`?

| Join type    | Result                                        | Why                                      |
| ------------ | --------------------------------------------- | ---------------------------------------- |
| `INNER JOIN` | 3 rows — Rahul is **missing**                 | Rahul has `manager_id = NULL` → no match |
| `LEFT JOIN`  | 4 rows — Rahul is shown with `manager = NULL` | All employees on the left are kept       |

The file uses `LEFT JOIN` so the top-level manager appears in the result.

### The result

| employee | manager |
| -------- | ------- |
| Rahul    | `NULL`  |
| Anjali   | Rahul   |
| Aman     | Rahul   |
| Neha     | Anjali  |

**Row count: 4.** (One row per employee.)

> **Note:** `AS employee` and `AS manager` rename the output columns. Without
> `AS`, the result would have two columns both called `name`, which is confusing.

### When to use a self join

- Manager → employee (`employees.manager_id`)
- Parent → child (a `categories` table with `parent_id`)
- Referral → referrer (a `users` table with `referred_by`)
- "Find rows that share a value with another row" (e.g. students in the same
  class)

---

## 11. All Join Types Together

### Side-by-side comparison on the school data

| Query                             | Result rows | Neha (no class) included? | Java (no students) included? |
| --------------------------------- | ----------- | ------------------------- | ---------------------------- |
| `INNER JOIN`                      | 3           | ❌ No                     | ❌ No                        |
| `LEFT JOIN` (students ↔ classes)  | 4           | ✅ Yes (class = `NULL`)   | ❌ No                        |
| `RIGHT JOIN` (students ↔ classes) | 4           | ❌ No                     | ✅ Yes (name = `NULL`)       |
| `CROSS JOIN`                      | 12          | ✅ Yes (in 3 rows)        | ✅ Yes (in 4 rows)           |

A small picture of what each join **keeps**:

```
INNER JOIN     only the middle (matches)        →  3 rows
LEFT JOIN      left + matches                   →  4 rows
RIGHT JOIN     right + matches                  →  4 rows
FULL JOIN      left + right + matches           →  5 rows  (not in day-5.sql)
CROSS JOIN     every pair (no ON)               → 12 rows
```

### Join types in one table

| Join          | Keeps                                         | Use when                                     |
| ------------- | --------------------------------------------- | -------------------------------------------- |
| `INNER JOIN`  | Only rows that match on both sides            | You need complete links only                 |
| `LEFT JOIN`   | All rows from the left table, matched or not  | You must keep the first table's rows         |
| `RIGHT JOIN`  | All rows from the right table, matched or not | You must keep the second table's rows        |
| `FULL JOIN`   | All rows from both sides                      | You need rows with no partner on either side |
| `CROSS JOIN`  | Every combination of rows (no `ON` needed)    | You truly need all pairs                     |
| **Self join** | A table joined to itself with two aliases     | Rows point to other rows in the same table   |

> **Note:** `FULL JOIN` is not in `day-5.sql`. It is the only one missing from
> the set. On the school data it would return 5 rows: the 3 matches, Neha with
> `class_name = NULL`, and Java with `name = NULL`.

### How to choose a join

```mermaid
flowchart TD
    A["Two tables: A and B"] --> B{"Do you need all pairs?"}
    B -->|Yes| C["CROSS JOIN"]
    B -->|No| D{"Does the question mention rows with no match?"}
    D -->|No| E["INNER JOIN"]
    D -->|Yes| F{"Which side must stay whole?"}
    F -->|"Left (FROM) table"| G["LEFT JOIN"]
    F -->|"Right (JOIN) table"| H["RIGHT JOIN"]
    F -->|"Both"| I["FULL JOIN"]
```

---

## 12. Views (`CREATE VIEW`)

### The idea

A **view** is a saved query with a name. You give the query a name, then write
`SELECT * FROM that_name` instead of writing the whole join again.

```sql
CREATE VIEW student_classes AS
SELECT s.name, c.class_name
FROM students s
INNER JOIN classes c
ON s.class_id = c.class_id;
```

Then use it like a table:

```sql
SELECT * FROM student_classes;
```

### Why it helps

- **Less repetition.** Write the join once, use it everywhere.
- **Simpler queries.** Users write `SELECT * FROM student_classes` instead of
  a 4-line join.
- **One place to change.** If the join changes, you update the view once.
- **Hide complexity.** You can give others the view and not the base tables.

In the SQL comment, a view is compared to **a variable**. That is a helpful
picture for a beginner: you store the query under a name and "call" the name
later. But a view is **not** a real variable. It is a saved query definition.

### How a view really works

| Question                                       | Answer                                            |
| ---------------------------------------------- | ------------------------------------------------- |
| Does a view store its own rows?                | ❌ No. A plain view stores only the query.        |
| Does it show new data when tables change?      | ✅ Yes. Each `SELECT` runs the saved query again. |
| Does it take extra disk space for rows?        | ❌ No (plain views do not copy data).             |
| Can you use `WHERE`, `JOIN`, `ORDER BY` on it? | ✅ Yes. It works like a read-only table.          |
| Can you `INSERT`/`UPDATE`/`DELETE` through it? | Only simple views; avoid it here.                 |

### The result of `SELECT * FROM student_classes;`

| name   | class_name |
| ------ | ---------- |
| Rahul  | JavaScript |
| Anjali | Python     |
| Aman   | JavaScript |

This is the same result as Section 6's `INNER JOIN`, because the view saved
that exact query.

### Views are live

```sql
-- Add a new student in class 101
INSERT INTO students (student_id, name, class_id) VALUES (5, 'Vikram', 101);

SELECT * FROM student_classes;
-- Vikram now appears in the view — the view re-runs its join each time.
```

### Change a view

```sql
CREATE OR REPLACE VIEW student_classes AS
SELECT s.name, c.class_name
FROM students s
LEFT JOIN classes c
ON s.class_id = c.class_id;
```

`CREATE OR REPLACE` updates the saved query. Use it instead of dropping and
recreating the view.

### View with a column name list

If you want friendlier column names, list them after the view name:

```sql
CREATE OR REPLACE VIEW student_classes (student_name, class_name) AS
SELECT s.name, c.class_name
FROM students s
INNER JOIN classes c
ON s.class_id = c.class_id;
```

The result columns are now `student_name` and `class_name`.

### When to use a view

- The same join appears in many queries.
- You want a clear, meaningful name for a common question ("which students
  are in which class?").
- You want to give another person a simple read-only source.

> **⚠️ Note:** A view **does not filter access by itself**. It is not a
> security feature. Use it for clarity and reuse, not for protection.

---

## 13. `HAVING` and `WHERE`

### The idea

`GROUP BY` puts rows into groups. Then an aggregate counts or sums each group.
`HAVING` filters **the groups** after they are built.

```sql
SELECT class_id, COUNT(*) AS total_students
FROM students
GROUP BY class_id
HAVING COUNT(*) > 1;
```

### Read it line by line

| Line                                          | Meaning                                              |
| --------------------------------------------- | ---------------------------------------------------- |
| `SELECT class_id, COUNT(*) AS total_students` | Show the class and how many students it has.         |
| `FROM students`                               | Use the students table.                              |
| `GROUP BY class_id`                           | Make one group for each `class_id`.                  |
| `HAVING COUNT(*) > 1`                         | Keep only the groups with **more than one** student. |

### Step-by-step trace

`GROUP BY class_id` builds these groups first:

| `class_id` | Students in the group | `COUNT(*)` |
| ---------- | --------------------- | ---------- |
| 101        | Rahul, Aman           | 2          |
| 102        | Anjali                | 1          |
| `NULL`     | Neha                  | 1          |

Then `HAVING COUNT(*) > 1` keeps only the group with count **greater than 1**:

| `class_id` | total_students |
| ---------- | -------------- |
| 101        | 2              |

**Row count: 1.** (The class `101` has two students. Class `102` and the
`NULL` group each have one, so they are removed.)

> **Note:** `NULL` is a valid **group key**. All rows with `class_id = NULL`
> are put into one group. In this data that group has one row (Neha), so
> `HAVING COUNT(*) > 1` removes it.

### `WHERE` vs `HAVING`

This is the main difference in one table:

| Feature               | `WHERE`                             | `HAVING`              |
| --------------------- | ----------------------------------- | --------------------- |
| Filters what?         | **Rows**                            | **Groups**            |
| Runs when?            | **Before** `GROUP BY`               | **After** `GROUP BY`  |
| Position in the query | After `FROM`, **before** `GROUP BY` | **After** `GROUP BY`  |
| Can use aggregates?   | ❌ No (`COUNT`, `SUM`, `AVG`, …)    | ✅ Yes                |
| Example               | `WHERE class_id = 101`              | `HAVING COUNT(*) > 1` |

### The order inside a query

Write the parts in this order:

```
SELECT  →  FROM  →  WHERE  →  GROUP BY  →  HAVING  →  ORDER BY
```

Run order (a simplified idea of what the database does):

```
1. FROM / JOIN   →  find the rows
2. WHERE         →  remove rows you do not want
3. GROUP BY      →  build the groups
4. HAVING        →  remove groups you do not want
5. SELECT        →  compute the output columns
6. ORDER BY      →  sort the result
```

### Why `WHERE` fails after `GROUP BY`

```sql
-- ❌ This is a syntax error: WHERE must come before GROUP BY
SELECT class_id, COUNT(*) AS total_students
FROM students
GROUP BY class_id
WHERE COUNT(*) > 1;
```

`WHERE` filters **rows**, and at the point where `WHERE` runs, the groups do
not exist yet. `COUNT(*)` has no value to check. Use `HAVING` instead.

### Why an aggregate fails in `WHERE`

```sql
-- ❌ This is an error: an aggregate function cannot be in WHERE
SELECT class_id, COUNT(*) AS total_students
FROM students
WHERE COUNT(*) > 1
GROUP BY class_id;
```

`WHERE` checks **each row one at a time**. `COUNT(*)` counts a whole group, so
it is not known per row. To filter on a count, use `HAVING`.

### `WHERE` and `HAVING` together

You can use **both** in one query. `WHERE` filters rows first, and `HAVING`
filters the groups after:

```sql
SELECT class_id, COUNT(*) AS total_students
FROM students
WHERE class_id IS NOT NULL        -- drop students with no class (rows)
GROUP BY class_id
HAVING COUNT(*) > 1;              -- then keep groups with more than one student
```

Steps:

```
students (4 rows)
  → WHERE removes Neha (3 rows)
  → GROUP BY makes groups: 101 (2), 102 (1)
  → HAVING keeps 101 (2)
```

Result: the same single row `101 | 2`. Here the result does not change, but
the two filters do **different** jobs.

### `HAVING` with `JOIN`

The school query shows the class **id**. To show the class **name** instead,
join `classes` first, then group:

```sql
SELECT c.class_name, COUNT(*) AS total_students
FROM students s
INNER JOIN classes c
ON s.class_id = c.class_id
GROUP BY c.class_name
HAVING COUNT(*) > 1;
```

| class_name | total_students |
| ---------- | -------------- |
| JavaScript | 2              |

> **⚠️ Note:** The join removes Neha (no class), so the `NULL` group is gone
> before `GROUP BY` runs. That is a difference from Section 13's first query.
> Joins remove unmatched rows; `WHERE` also removes rows. Both act **before**
> grouping.

---

## 14. Full Walkthrough

`day-5.sql` in the order it runs:

```
┌────────────────────────────────────────┐
│ CREATE classes, students + INSERT      │  SETUP
│ 3 classes, 4 students                  │
└──────────────────┬─────────────────────┘
                   ▼
┌────────────────────────────────────────┐
│ SELECT * FROM classes / students       │  CHECK THE DATA
└──────────────────┬─────────────────────┘
                   ▼
┌────────────────────────────────────────┐
│ INNER JOIN                             │  3 rows (matches only)
│ LEFT JOIN                              │  4 rows (Neha + NULL)
│ RIGHT JOIN                             │  4 rows (Java + NULL)
│ CROSS JOIN                             │ 12 rows (all pairs)
└──────────────────┬─────────────────────┘
                   ▼
┌────────────────────────────────────────┐
│ employees + self join                  │  4 rows (Rahul = NULL)
│ LEFT JOIN employees e ↔ m              │
└──────────────────┬─────────────────────┘
                   ▼
┌────────────────────────────────────────┐
│ VIEW student_classes                   │  3 rows (saved INNER JOIN)
└──────────────────┬─────────────────────┘
                   ▼
┌────────────────────────────────────────┐
│ GROUP BY + HAVING COUNT(*) > 1         │  1 row (class 101 | 2)
└────────────────────────────────────────┘
```

### Object summary

| Object            | Type  | Key columns                          | Notes                               |
| ----------------- | ----- | ------------------------------------ | ----------------------------------- |
| `classes`         | Table | `class_id` PK                        | 3 rows; `class_name` `NOT NULL`     |
| `students`        | Table | `student_id` PK, `class_id` join col | 4 rows; `class_id` allows `NULL`    |
| `employees`       | Table | `employee_id` PK, `manager_id` FK    | 4 rows; FK points to the same table |
| `student_classes` | View  | —                                    | Saved `INNER JOIN` query; 3 rows    |

### Check the structure

```sql
\d classes
\d students
\d employees
\dv student_classes
```

`psql` shows `PRIMARY KEY` and the self-referencing `fk_manager` foreign key.
`\dv` lists views.

### Check the results

```sql
-- INNER JOIN: 3 rows
SELECT s.name, c.class_name
FROM students s
INNER JOIN classes c
ON s.class_id = c.class_id;

-- LEFT JOIN: 4 rows, Neha -> NULL
SELECT s.name, c.class_name
FROM students s
LEFT JOIN classes c
ON s.class_id = c.class_id;

-- RIGHT JOIN: 4 rows, Java -> NULL name
SELECT s.name, c.class_name
FROM students s
RIGHT JOIN classes c
ON s.class_id = c.class_id;

-- CROSS JOIN: 12 rows
SELECT s.name, c.class_name
FROM students s
CROSS JOIN classes c;

-- Self join: 4 rows, Rahul -> NULL manager
SELECT e.name AS employee, m.name AS manager
FROM employees e
LEFT JOIN employees m
ON e.manager_id = m.employee_id;

-- View: 3 rows
SELECT * FROM student_classes;

-- HAVING: 1 row (101 | 2)
SELECT class_id, COUNT(*) AS total_students
FROM students
GROUP BY class_id
HAVING COUNT(*) > 1;
```

---

## 15. Common Mistakes

| Mistake                                              | Result                                         | Fix                                         |
| ---------------------------------------------------- | ---------------------------------------------- | ------------------------------------------- |
| Forgetting the `ON` clause                           | Error, or a huge unintended cross join         | Add `ON left.key = right.key`               |
| Using `INNER JOIN` when some rows have no match      | Missing rows (Neha, Java)                      | Use `LEFT`/`RIGHT` join as needed           |
| Using `WHERE` after `GROUP BY`                       | Syntax error                                   | Use `HAVING`                                |
| Using `COUNT(*)` inside `WHERE`                      | Error                                          | Use `HAVING COUNT(*) > 1`                   |
| Filtering on a group condition in `WHERE`            | Error or wrong result                          | Move the condition to `HAVING`              |
| Thinking `NULL = NULL` is true in `ON`               | Neha never matches                             | Use `LEFT JOIN` to keep her, or `IS NULL`   |
| Writing `ON s.class_id = c.class_id` without aliases | Works but harder to read                       | Add aliases `s`, `c` and use them           |
| Self join without aliases                            | Error: table name is not unique                | Use two aliases: `e` and `m`                |
| Self join with `INNER JOIN`                          | Top-level manager (Rahul) disappears           | Use `LEFT JOIN` to keep every employee      |
| Writing `SELECT name` when both tables have `name`   | Error: column reference is ambiguous           | Qualify it: `s.name`, `c.name`              |
| Expecting a fixed row order without `ORDER BY`       | Order may change between runs                  | Add `ORDER BY`                              |
| `CROSS JOIN` on big tables                           | Millions of rows, slow query                   | Check `rows × rows` first                   |
| Expecting a view to store data                       | Data changes in base tables appear in the view | Remember: a view re-runs its query          |
| Dropping a view with `DROP TABLE`                    | Error                                          | Use `DROP VIEW`                             |
| Running the script twice                             | "already exists" errors                        | Use a fresh database, or drop objects first |

---

## 16. Practice Exercises

Try these on the tables from `day-5.sql`.

1. **Predict the rows.** Which students appear in an `INNER JOIN`? Which
   students and classes appear in a `LEFT JOIN`? Which in a `RIGHT JOIN`?
2. **Row count.** How many rows does `FROM students CROSS JOIN classes` return?
   Explain why.
3. **Class names with students.** Write a query that lists every class name
   with the names of its students, **including** classes with no students.
4. **Students with no class.** Write a query that lists the names of students
   who have no class (hint: `class_id IS NULL`).
5. **Count per class.** Write a query that shows each `class_name` and its
   number of students, sorted from most to fewest.
6. **`HAVING` practice.** Show the classes that have **more than one** student,
   using the class **name** instead of the id.
7. **Self join.** Write a query that lists each employee and their manager,
   including Rahul (whose manager is `NULL`).
8. **Managers only.** Write a query that lists the names of employees who
   manage **at least one** other employee.
9. **View.** Create a view `student_class_names` that shows `student_name` and
   `class_name` using a `LEFT JOIN`. Then query it.
10. **`WHERE` or `HAVING`?** For each condition, say which clause to use:
    - `class_id = 101`
    - `COUNT(*) > 2`
    - `name = 'Rahul'`
    - `AVG(score) >= 50`

---

## 17. Answers

### 1. Predict the rows

- `INNER JOIN`: Rahul, Anjali, Aman (3 rows). Neha and Java do not match.
- `LEFT JOIN`: Rahul, Anjali, Aman, and Neha (`class_name = NULL`). 4 rows.
- `RIGHT JOIN`: Rahul, Aman (JavaScript), Anjali (Python), and
  `name = NULL` for Java. 4 rows.

### 2. Row count

**12 rows** — `4 students × 3 classes`. A `CROSS JOIN` has no `ON` condition,
so every student is paired with every class.

### 3. Class names with students

```sql
SELECT c.class_name, s.name AS student
FROM classes c
LEFT JOIN students s
ON s.class_id = c.class_id
ORDER BY c.class_name, s.name;
```

| class_name | student |
| ---------- | ------- |
| Java       | `NULL`  |
| JavaScript | Aman    |
| JavaScript | Rahul   |
| Python     | Anjali  |

Start from `classes` so empty classes stay on the left of the `LEFT JOIN`.

### 4. Students with no class

```sql
SELECT name
FROM students
WHERE class_id IS NULL;
```

| name |
| ---- |
| Neha |

> Use `IS NULL`, not `= NULL`. `NULL = NULL` is not true, so `= NULL` returns
> no rows.

### 5. Count per class

```sql
SELECT c.class_name, COUNT(s.student_id) AS total_students
FROM classes c
LEFT JOIN students s
ON s.class_id = c.class_id
GROUP BY c.class_name
ORDER BY total_students DESC;
```

| class_name | total_students |
| ---------- | -------------- |
| JavaScript | 2              |
| Python     | 1              |
| Java       | 0              |

> **⚠️ Note:** Use `COUNT(s.student_id)`, not `COUNT(*)`. With a `LEFT JOIN`,
> `COUNT(*)` counts the empty row for Java as `1`. `COUNT(s.student_id)` returns
> `0` because `s.student_id` is `NULL`. Day 4 makes the same point.

### 6. `HAVING` practice

```sql
SELECT c.class_name, COUNT(*) AS total_students
FROM students s
INNER JOIN classes c
ON s.class_id = c.class_id
GROUP BY c.class_name
HAVING COUNT(*) > 1;
```

| class_name | total_students |
| ---------- | -------------- |
| JavaScript | 2              |

### 7. Self join

```sql
SELECT e.name AS employee, m.name AS manager
FROM employees e
LEFT JOIN employees m
ON e.manager_id = m.employee_id;
```

| employee | manager |
| -------- | ------- |
| Rahul    | `NULL`  |
| Anjali   | Rahul   |
| Aman     | Rahul   |
| Neha     | Anjali  |

### 8. Managers only

```sql
SELECT m.name AS manager, COUNT(*) AS reports
FROM employees e
INNER JOIN employees m
ON e.manager_id = m.employee_id
GROUP BY m.name
ORDER BY reports DESC;
```

| manager | reports |
| ------- | ------- |
| Rahul   | 2       |
| Anjali  | 1       |

Here `INNER JOIN` is correct: we only want employees who **have** reports.
The `e` side gives the workers with a `manager_id` (Anjali, Aman, Neha). The
`m` side gives their managers (Rahul, Rahul, Anjali). `GROUP BY m.name` then
counts how many workers report to each manager. Rahul has no manager himself,
so his own row does not add to the count.

### 9. View

```sql
CREATE OR REPLACE VIEW student_class_names (student_name, class_name) AS
SELECT s.name, c.class_name
FROM students s
LEFT JOIN classes c
ON s.class_id = c.class_id;

SELECT * FROM student_class_names;
```

| student_name | class_name |
| ------------ | ---------- |
| Rahul        | JavaScript |
| Anjali       | Python     |
| Aman         | JavaScript |
| Neha         | `NULL`     |

### 10. `WHERE` or `HAVING`?

| Condition          | Clause   | Why                               |
| ------------------ | -------- | --------------------------------- |
| `class_id = 101`   | `WHERE`  | Filters single rows               |
| `COUNT(*) > 2`     | `HAVING` | Uses an aggregate, filters groups |
| `name = 'Rahul'`   | `WHERE`  | Filters single rows               |
| `AVG(score) >= 50` | `HAVING` | Uses an aggregate, filters groups |

---

## 18. Quick Summary

- A `JOIN` reads rows from two tables and puts matching rows side by side. It
  does not change the tables.
- Read a join in four parts: `FROM` (left table), `JOIN` (right table), `ON`
  (match condition), `SELECT` (columns to show).
- Table **aliases** (`students s`) make the query short and clear. Both tables
  often have a column called `name`, so qualify it: `s.name`.
- `INNER JOIN` keeps **only matches**. Unmatched rows disappear.
- `LEFT JOIN` keeps **all left rows**; missing right values become `NULL`.
- `RIGHT JOIN` keeps **all right rows**; missing left values become `NULL`.
  You can usually swap the tables and use `LEFT JOIN` instead.
- `CROSS JOIN` has **no `ON`** and keeps **every pair**. Rows = left × right.
- `NULL` in a join key **never matches**. `NULL = 101` is unknown, not true.
- A **self join** joins a table to itself with **two aliases** (`e` and `m`).
  It is used when rows point to other rows in the same table.
- For a self join of employees, use `LEFT JOIN` so the top-level manager stays.
- A **view** saves a query under a name. It stores the query, not the rows.
  Each `SELECT` runs the saved query again, so it shows current data.
- Use `CREATE OR REPLACE VIEW` to change a view, and `DROP VIEW` to remove it.
- `WHERE` filters **rows** before `GROUP BY`. `HAVING` filters **groups** after
  `GROUP BY`.
- Aggregate functions (`COUNT`, `SUM`, `AVG`, …) work in `HAVING`, not in
  `WHERE`.
- Query order: `SELECT → FROM → WHERE → GROUP BY → HAVING → ORDER BY`.
- Always predict the result and the row count before you run a join. The
  difference between 3 rows, 4 rows, and 12 rows in `day-5.sql` is the whole
  lesson.

> **Next:** practise with your own data. Build a small shop database
> (`customers`, `orders`, `products`), then write an `INNER JOIN`, a
> `LEFT JOIN`, a self join (`categories.parent_id`), a view, and a `HAVING`
> query. Reload the tables from `day-4.sql` if you need a bigger schema to
> practise on.
