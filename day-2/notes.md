# Day 2 Notes — Data Types, Constraints and SELECT

The file `day-2.sql` builds one table, `course_enrollments`. It stores students,
the courses they joined, the price, the rating, and extra course data.
It also has 12 sample rows, some queries, and an `ENUM` change.

## Quick look — basic constraints

| Constraint                  | Rule (in one line)                       | Stops                                                     |
| --------------------------- | ---------------------------------------- | --------------------------------------------------------- |
| `PRIMARY KEY`               | Unique and not empty. One per table.     | Two rows with the same ID. A row with no ID.              |
| `NOT NULL`                  | The column must have a value.            | Empty cells by mistake.                                   |
| `UNIQUE`                    | No two rows can have the same value.     | Duplicate values, e.g. the same email.                    |
| `CHECK (rule)`              | The value must pass the rule.            | Out-of-range data, e.g. `price > 0`. `NULL` still passes. |
| `DEFAULT value`             | Fills the value if the query gives none. | Missing values. The query value still wins.               |
| `FOREIGN KEY`               | The value must exist in another table.   | A link to a row that is not there.                        |
| `ENUM` type                 | The value must be in a fixed list.       | Typos and values outside the list.                        |
| `AUTO INCREMENT` / `SERIAL` | Adds the next number by itself.          | Manual ID numbers.                                        |

Rule to remember: `NOT NULL` = must have a value. `UNIQUE` = must be different.
`CHECK` = must be in range. `DEFAULT` = used only when empty.

## 1. Data types used

| Column              | Data type       | What it holds                      | Why this type                                                                                                                                                      |
| ------------------- | --------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `enrollment_id`     | `SERIAL`        | Auto number 1, 2, 3 ...            | A row needs a unique ID. `SERIAL` adds 1 each time.                                                                                                                |
| `student_name`      | `VARCHAR(50)`   | Short text                         | Number 50 is the max character count.                                                                                                                              |
| `email`             | `VARCHAR(100)`  | Text up to 100 characters          | An email can be longer than a name.                                                                                                                                |
| `course_name`       | `VARCHAR(50)`   | Short text                         | Same as a name.                                                                                                                                                    |
| `level`             | `VARCHAR(20)`   | Short text, then changed to `ENUM` | See section 4.                                                                                                                                                     |
| `price`             | `NUMERIC(8, 2)` | Exact money value                  | `8` is the total digits. `2` is the digits after the point. It stores `3499.99` with no rounding error. `FLOAT` can lose small values, so do not use it for money. |
| `enrolled_on`       | `DATE`          | A day, e.g. `2024-01-15`           | No time is needed.                                                                                                                                                 |
| `completion_status` | `BOOLEAN`       | `TRUE` or `FALSE`                  | Only two states exist.                                                                                                                                             |
| `rating`            | `INT`           | A whole number                     | A rating has no decimal part.                                                                                                                                      |
| `course_meta`       | `JSONB`         | Mixed details per course           | One course has `certificate`, another has `tools`, another has `labs`. `JSONB` stores each key and value and lets you query one key.                               |
| `skills`            | `TEXT[]`        | A list of text items               | One student can have many skills. An array keeps the list in one column.                                                                                           |

Tips:

- Use `TEXT` or `VARCHAR` for text. Use a length limit only if a real limit exists.
- Use `NUMERIC` for money. Use `INT` for counts.
- `JSONB` is good for data that changes shape. Do not use it for data you must
  check often; a normal column is easier to validate.

## 2. Constraints (data safety)

A constraint stops bad data before it goes into the table. The database checks
the rule on every `INSERT` and `UPDATE`.

| Constraint                       | On column                              | Rule                                  | What it stops                                 |
| -------------------------------- | -------------------------------------- | ------------------------------------- | --------------------------------------------- |
| `PRIMARY KEY`                    | `enrollment_id`                        | Unique and not empty                  | Two rows with the same ID. A row with no ID.  |
| `NOT NULL`                       | `student_name`, `email`, `course_name` | Must have a value                     | A student with no name or no email.           |
| `UNIQUE`                         | `email`                                | No two rows with the same email       | One person joining twice with the same email. |
| `CHECK (price > 0)`              | `price`                                | The price must be above 0             | A free or negative price by mistake.          |
| `CHECK (rating BETWEEN 1 AND 5)` | `rating`                               | 1 to 5, or empty                      | A rating of 0 or 99.                          |
| `DEFAULT CURRENT_DATE`           | `enrolled_on`                          | Uses today's date if no date is given | A missing date.                               |
| `DEFAULT FALSE`                  | `completion_status`                    | Starts as not complete                | A missing value.                              |

Important points:

- `NOT NULL` keeps a column filled. `UNIQUE` keeps it different. `CHECK` keeps
  it in a range. Each one does a different job.
- A `CHECK` rule does not block `NULL`. `rating` can be `NULL` (Bob, David,
  Henry and Mia have no rating). This is why `CHECK (rating BETWEEN 1 AND 5)` has
  no `NOT NULL` on the column — a student can rate later.
- `DEFAULT` only fills a missing value. If the query gives a value, the query
  value wins. For example, row 1 gives `'2024-01-15'`, so the default is not used.
- `PRIMARY KEY` is a `NOT NULL` plus a `UNIQUE` in one rule.

## 3. SELECT and clauses

The file uses these queries:

```sql
-- Read all rows and all columns.
SELECT * FROM course_enrollments;

-- Read one key from the JSONB column with ->>
-- ->> returns text. -> returns JSON. Use -> only if you need the JSON type.
SELECT course_meta ->> 'instructor' FROM course_enrollments;
```

### Array checks

```sql
-- ANY: is 'React' one item in the skills list?
SELECT * FROM course_enrollments WHERE 'React' = ANY(skills);

-- @> : does the list contain the given list?
SELECT * FROM course_enrollments WHERE skills @> ARRAY['React'];

-- @> with two items: the row must have BOTH 'React' and 'HTML'.
SELECT * FROM course_enrollments WHERE skills @> ARRAY['React', 'HTML'];
```

- `= ANY(skills)` is easy to read for one value.
- `@>` is better for many values. It only returns a row if the row has all
  the items in the given array.

### More clauses to try

```sql
-- WHERE: filter rows.
-- Only rows that are complete.
SELECT student_name, course_name
FROM course_enrollments
WHERE completion_status = TRUE;

-- ORDER BY: sort the result (ASC = small to big, DESC = big to small).
SELECT student_name, price
FROM course_enrollments
ORDER BY price DESC;

-- AND: two conditions must both be true.
SELECT student_name, course_name, price
FROM course_enrollments
WHERE level = 'Beginner' AND price < 800;

-- OR: at least one condition must be true.
SELECT student_name, level
FROM course_enrollments
WHERE level = 'Advanced' OR level = 'Intermediate';

-- IN: the value must be in a list.
SELECT student_name, level
FROM course_enrollments
WHERE level IN ('Beginner', 'Advanced');

-- IS NULL: find rows where a value is missing.
SELECT student_name, rating
FROM course_enrollments
WHERE rating IS NULL;

-- BETWEEN: a value inside a range (both ends included).
SELECT student_name, rating
FROM course_enrollments
WHERE rating BETWEEN 4 AND 5;

-- LIKE: text pattern. % means any number of characters.
SELECT student_name, email
FROM course_enrollments
WHERE email LIKE '%@email.com';

-- LIMIT: return only the first N rows. Use it with ORDER BY for a top list.
SELECT student_name, price
FROM course_enrollments
ORDER BY price DESC
LIMIT 3;

-- COUNT: count rows, not data.
SELECT COUNT(*) FROM course_enrollments;
```

### LIKE patterns (from the file)

`%` = any number of characters (zero or more). `_` = exactly one character.

| Pattern | Matches | Example in the file |
|---|---|---|
| `'L%'` | Starts with `L` | `student_name LIKE 'L%'` |
| `'%er'` | Ends with `er` | `student_name LIKE '%er'` |
| `'%ia%'` | Has `ia` anywhere | `student_name LIKE '%ia%'` |
| `'__________s'` | 10 any characters, then `s` (11 in total) | `student_name LIKE '__________s'` |
| `'Mi________'` | Starts with `Mi`, 10 characters long | `student_name LIKE 'Mi________'` |
| `'%s'` with `NOT LIKE` | Names that do NOT end with `s` | `student_name NOT LIKE '%s'` |
| `'l%'` with `ILIKE` | Starts with `l` or `L` (ignores case) | `student_name ILIKE 'l%'` |

Note: one `_` is one character. To check a length, count the underscores too.
`'Mi________'` is `Mi` plus 8 underscores = 10 characters.
`ILIKE` is a PostgreSQL feature. `NOT LIKE` is the reverse of `LIKE`.

### Sorting and top rows (from the file)

```sql
-- Highest price first.
SELECT student_name, price FROM course_enrollments ORDER BY price DESC;

-- Newest 5 enrollments.
SELECT * FROM course_enrollments ORDER BY enrolled_on DESC LIMIT 5;

-- Each level one time only.
SELECT DISTINCT level FROM course_enrollments;
```

`ORDER BY` runs before `LIMIT`. So `ORDER BY ... DESC LIMIT 5` gives the top 5,
not 5 random rows.

Clause order in one query:

```sql
SELECT student_name, price
FROM course_enrollments
WHERE completion_status = TRUE
ORDER BY price DESC
LIMIT 5;
```

Read it in this order: choose the table (`FROM`), filter the rows (`WHERE`),
sort them (`ORDER BY`), then take a few (`LIMIT`).

## 4. ENUM (controlled values)

`level` first used `VARCHAR(20)`. `VARCHAR` accepts any text, so a typo like
`'Begginer'` would be saved.

The file fixes this with an `ENUM`:

```sql
CREATE TYPE course_level AS ENUM('Beginner', 'Intermediate', 'Advanced');

ALTER TABLE course_enrollments
ALTER COLUMN level TYPE course_level
USING level::course_level;
```

- `CREATE TYPE ... AS ENUM` makes a list of allowed values.
- `ALTER TABLE ... ALTER COLUMN ... TYPE` changes the column type.
- `USING level::course_level` converts the old text values to the new type.
  The old values must match a value in the list, or the change fails.
- Now the database rejects any level that is not one of the three values.

## 5. Quick summary

- Data types set what shape a value has. Constraints set what values are safe.
- `NUMERIC` keeps money exact. `JSONB` holds mixed data. Arrays hold lists.
- `NOT NULL`, `UNIQUE`, `PRIMARY KEY` and `CHECK` protect the data.
- `DEFAULT` fills missing values. `ENUM` limits a column to a fixed list.
- `SELECT` reads data. Clauses: `WHERE`, `ORDER BY`, `LIMIT`, `DISTINCT`,
  `AND`, `OR`, `IN`, `IS NULL`, `BETWEEN`, `LIKE`, `GROUP BY`, `HAVING`.
