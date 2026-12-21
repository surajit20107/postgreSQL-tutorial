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

`LIKE` compares text with a pattern. Two symbols make a pattern:

| Symbol      | Meaning                              | Example                           |
| ----------- | ------------------------------------ | --------------------------------- |
| `%`         | Any number of characters (0 or more) | `'L%'` = starts with `L`          |
| `_`         | Exactly one character                | `'Mi__'` = `Mi` plus 2 characters |
| (no symbol) | The text must match exactly          | `'Mia'` = only `Mia`              |

Each query below is a full example. The last column shows the rows it returns
from the 12 sample rows in `day-2.sql`.

| Pattern             | Meaning                                   | Query                                                                     | Returns                                |
| ------------------- | ----------------------------------------- | ------------------------------------------------------------------------- | -------------------------------------- |
| `'L%'`              | Name starts with `L`                      | `SELECT * FROM course_enrollments WHERE student_name LIKE 'L%';`          | No rows (no name starts with L)        |
| `'%er'`             | Name ends with `er`                       | `SELECT * FROM course_enrollments WHERE student_name LIKE '%er';`         | Mia Turner                             |
| `'%ia%'`            | Name has `ia` anywhere                    | `SELECT * FROM course_enrollments WHERE student_name LIKE '%ia%';`        | Mia Turner, Isabella Taylor            |
| `'__________s'`     | 10 any characters, then `s` (11 in total) | `SELECT * FROM course_enrollments WHERE student_name LIKE '__________s';` | Noah Harris, Frank Davis, Jack Thomas  |
| `'Mi________'`      | Starts with `Mi`, exactly 10 characters   | `SELECT * FROM course_enrollments WHERE student_name LIKE 'Mi________';`  | Mia Turner                             |
| `'%s'` + `NOT LIKE` | Name does NOT end with `s`                | `SELECT * FROM course_enrollments WHERE student_name NOT LIKE '%s';`      | 8 rows, e.g. Alice Johnson, Mia Turner |
| `'l%'` + `ILIKE`    | Starts with `l` or `L` (ignores case)     | `SELECT * FROM course_enrollments WHERE student_name ILIKE 'l%';`         | No rows (no name starts with L or l)   |

Code with a short comment on each query:

```sql
-- Starts with 'L'. % is any text after L.
-- Returns no rows: no student name starts with L.
SELECT * FROM course_enrollments WHERE student_name LIKE 'L%';

-- Ends with 'er'. % is any text before er.
-- Returns: Mia Turner.
SELECT * FROM course_enrollments WHERE student_name LIKE '%er';

-- Has 'ia' anywhere. % on both sides = text before and after.
-- Returns: Mia Turner, Isabella Taylor.
SELECT * FROM course_enrollments WHERE student_name LIKE '%ia%';

-- 11 characters, ends with 's'.
-- 10 underscores = any 10 characters, then a literal 's'.
-- Returns: Noah Harris, Frank Davis, Jack Thomas.
SELECT * FROM course_enrollments WHERE student_name LIKE '__________s';

-- 10 characters, starts with 'Mi'.
-- 'Mi' (2) + 8 underscores (8) = 10 characters.
-- Returns: Mia Turner.
SELECT * FROM course_enrollments WHERE student_name LIKE 'Mi________';

-- NOT LIKE: the opposite of LIKE. Excludes names ending with 's'.
-- Returns the other 8 rows.
SELECT * FROM course_enrollments WHERE student_name NOT LIKE '%s';

-- ILIKE: like LIKE, but ignores case (PostgreSQL only).
-- 'l%' matches 'L...' and 'l...'. Returns no rows in this table.
SELECT * FROM course_enrollments WHERE student_name ILIKE 'l%';
```

How to count a length pattern: add the underscores and the fixed letters.

- `'__________s'` = 10 `_` + `s` = 11 characters.
- `'Mi________'` = `Mi` + 8 `_` = 10 characters.

Common mistakes:

- `LIKE` is case-sensitive in PostgreSQL. `'l%'` does not match `'L...'`. Use
  `ILIKE` for case-insensitive matching.
- `%s` matches `s` anywhere at the end only. It does not match `sun` at the start.
- `_` is one character, not one word. Count it carefully.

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

## 4. Operators and conditions

An operator compares two values. A condition is one comparison that gives
`TRUE`, `FALSE` or `NULL`. `WHERE` keeps only the rows where the condition is
`TRUE`.

### Comparison operators

| Operator          | Name                     | Meaning                                      | Example (from the file)                          |
| ----------------- | ------------------------ | -------------------------------------------- | ------------------------------------------------ |
| `=`               | Equal to                 | Same value                                   | `WHERE level = 'Beginner'`                       |
| `<>` or `!=`      | Not equal to             | Different value                              | `WHERE level <> 'Beginner'`                      |
| `>`               | Greater than             | Bigger value                                 | `WHERE price > 1000`                             |
| `<`               | Less than                | Smaller value                                | `WHERE price < 500`                              |
| `>=`              | Greater than or equal to | Bigger or same                               | `WHERE rating >= 4`                              |
| `<=`              | Less than or equal to    | Smaller or same                              | `WHERE price <= 499.00`                          |
| `BETWEEN a AND b` | Range                    | Value from `a` to `b`, both ends included    | `WHERE price BETWEEN 500 AND 1000`               |
| `IN (a, b)`       | In a list                | Value is one of the list items               | `WHERE level IN ('Beginner', 'Advanced')`        |
| `NOT IN (a, b)`   | Not in a list            | Value is not in the list                     | `WHERE level NOT IN ('Beginner')`                |
| `IS NULL`         | Is empty                 | No value in the column                       | `WHERE rating IS NULL`                           |
| `IS NOT NULL`     | Is not empty             | Has a value                                  | `WHERE rating IS NOT NULL`                       |
| `LIKE`            | Text pattern             | Text matches a pattern                       | `WHERE student_name LIKE 'M%'`                   |
| `ILIKE`           | Text pattern, no case    | Same as `LIKE`, ignores upper and lower case | `WHERE student_name ILIKE 'm%'`                  |
| `AND`             | Both true                | Two conditions must both be true             | `WHERE level = 'Beginner' AND price < 800`       |
| `OR`              | One true                 | At least one condition is true               | `WHERE level = 'Beginner' OR level = 'Advanced'` |
| `NOT`             | Reverse                  | Turns true to false, false to true           | `WHERE NOT completion_status`                    |

Notes:

- Use `<>` for not equal. `!=` also works in PostgreSQL, but `<>` is standard.
- `=` does not work with `NULL`. `WHERE rating = NULL` returns no rows. Use
  `IS NULL` instead.
- `NOT IN` with a `NULL` in the list can return no rows. Keep list items
  non-empty.
- `BETWEEN 500 AND 1000` is the same as `price >= 500 AND price <= 1000`.
- `AND` is stronger than `OR`. Use brackets to show your intent:
  `WHERE level = 'Beginner' AND (price < 500 OR rating = 5)`.

### Code examples

```sql
-- Equal to
SELECT student_name, level
FROM course_enrollments
WHERE level = 'Beginner';

-- Not equal to
SELECT student_name, level
FROM course_enrollments
WHERE level <> 'Beginner';

-- Greater than
SELECT student_name, price
FROM course_enrollments
WHERE price > 1000;

-- Less than
SELECT student_name, price
FROM course_enrollments
WHERE price < 500;

-- Greater than or equal to
SELECT student_name, rating
FROM course_enrollments
WHERE rating >= 4;

-- Less than or equal to
SELECT student_name, price
FROM course_enrollments
WHERE price <= 499.00;

-- Range (both ends included)
SELECT student_name, price
FROM course_enrollments
WHERE price BETWEEN 500 AND 1500;

-- In a list
SELECT student_name, level
FROM course_enrollments
WHERE level IN ('Beginner', 'Advanced');

-- Not in a list
SELECT student_name, level
FROM course_enrollments
WHERE level NOT IN ('Beginner');

-- Is empty
SELECT student_name, rating
FROM course_enrollments
WHERE rating IS NULL;

-- Is not empty
SELECT student_name, rating
FROM course_enrollments
WHERE rating IS NOT NULL;

-- AND: both conditions true
SELECT student_name, level, price
FROM course_enrollments
WHERE level = 'Beginner' AND price < 800;

-- OR: one condition true
SELECT student_name, level
FROM course_enrollments
WHERE level = 'Advanced' OR level = 'Intermediate';

-- NOT: reverse the condition
SELECT student_name, completion_status
FROM course_enrollments
WHERE NOT completion_status;

-- Brackets with AND and OR
SELECT student_name, level, price, rating
FROM course_enrollments
WHERE level = 'Beginner' AND (price < 500 OR rating = 5);
```

### Quick result notes

| Query                   | Rows from `day-2.sql`                    |
| ----------------------- | ---------------------------------------- |
| `level = 'Beginner'`    | Alice, Carol, Emma, Mia, Grace, Jack (6) |
| `price > 1000`          | Bob, Noah, David, Frank, Henry (5)       |
| `price <= 499.00`       | Alice, Emma, Mia (3)                     |
| `rating IS NULL`        | Bob, David, Mia, Henry (4)               |
| `NOT completion_status` | Bob, David, Mia, Frank, Henry, Jack (6)  |

## 5. ENUM (controlled values)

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

## 6. Quick summary

- Data types set what shape a value has. Constraints set what values are safe.
- `NUMERIC` keeps money exact. `JSONB` holds mixed data. Arrays hold lists.
- `NOT NULL`, `UNIQUE`, `PRIMARY KEY` and `CHECK` protect the data.
- `DEFAULT` fills missing values. `ENUM` limits a column to a fixed list.
- `SELECT` reads data. Clauses: `WHERE`, `ORDER BY`, `LIMIT`, `DISTINCT`,
  `AND`, `OR`, `IN`, `IS NULL`, `BETWEEN`, `LIKE`, `GROUP BY`, `HAVING`.
