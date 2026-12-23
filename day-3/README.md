# 🗄️ SQL Notes — Day 3: Changing Tables and `CASE` Logic

Day 3 covers two big topics:

1. **`ALTER TABLE`** — change a table after it already exists. Add columns, drop
   columns, rename columns, change data types, set defaults, and add or remove
   `NOT NULL` rules.
2. **`CASE` expressions** — make decisions inside SQL. It works like
   `if / else` in a normal programming language.

Every example comes from `day-3.sql`. The file builds `movies`, changes it many
times, then builds `viewer_activity` and `platform_movies` to practise `CASE`.

---

## 📑 Table of Contents

1. [What You Will Learn](#1-what-you-will-learn)
2. [How to Run the Code](#2-how-to-run-the-code)
3. [Part 1 — Changing a Table (`ALTER TABLE`)](#3-part-1--changing-a-table-alter-table)
4. [Adding Columns](#4-adding-columns)
5. [Dropping Columns](#5-dropping-columns)
6. [Renaming Columns and Tables](#6-renaming-columns-and-tables)
7. [Changing a Data Type](#7-changing-a-data-type)
8. [Defaults: `SET DEFAULT` and `DROP DEFAULT`](#8-defaults-set-default-and-drop-default)
9. [`NOT NULL`: Adding and Dropping the Rule](#9-not-null-adding-and-dropping-the-rule)
10. [Safe Workflow: Fix Data Before Adding a Rule](#10-safe-workflow-fix-data-before-adding-a-rule)
11. [Part 2 — `CASE` Expressions](#11-part-2--case-expressions)
12. [`CASE` in `SELECT`](#12-case-in-select)
13. [`CASE` in `WHERE`](#13-case-in-where)
14. [`CASE` in `ORDER BY`](#14-case-in-order-by)
15. [`CASE` with Aggregations](#15-case-with-aggregations)
16. [Nested `CASE`](#16-nested-case)
17. [`CASE` with `UPDATE` and `INSERT`](#17-case-with-update-and-insert)
18. [Full Walkthrough](#18-full-walkthrough)
19. [Common Mistakes](#19-common-mistakes)
20. [Practice Exercises](#20-practice-exercises)
21. [Next Steps](#21-next-steps)

---

## 1. What You Will Learn

After this guide you will be able to:

- ✅ Add one column or many columns with `ALTER TABLE ... ADD COLUMN`
- ✅ Remove columns safely with `DROP COLUMN`
- ✅ Rename columns and tables
- ✅ Change a column's data type, with and without `USING`
- ✅ Set and remove `DEFAULT` values
- ✅ Add and remove `NOT NULL` rules without breaking existing data
- ✅ Write `CASE` logic in `SELECT`, `WHERE`, `ORDER BY`, aggregates, and `UPDATE`
- ✅ Nest `CASE` inside another `CASE`

---

## 2. How to Run the Code

### Option A: Run in PostgreSQL (recommended)

**1. Connect to a default database** (needed because `day-3.sql` runs
`CREATE DATABASE movie_db`):

```bash
psql -d postgres
```

**2. Run the script file:**

```bash
psql -d postgres -f day-3.sql
```

**3. Or paste the code yourself** into the `psql` prompt, one block at a time.
Press Enter after each statement.

> **Tip:** `CREATE DATABASE` must run outside a transaction. Run it with `psql`
> directly, not inside a tool that wraps statements in a transaction.

### Option B: Run online (no install)

1. Open [https://www.db-fiddle.com](https://www.db-fiddle.com).
2. Choose **PostgreSQL** as the database.
3. Paste the code into the query editor.
4. Skip or change `CREATE DATABASE movie_db;` — online tools usually give you
   one database already.
5. Run each statement one at a time to see the result.

> **Note:** The script is **not idempotent**. Run it only one time in a fresh
> database. A second run fails with "already exists" errors.

---

## 3. Part 1 — Changing a Table (`ALTER TABLE`)

`ALTER TABLE` changes the **structure** of a table. It does not change the
data inside the rows, except when you change a type or drop a column.

| Change            | Command                                           |
| ----------------- | ------------------------------------------------- |
| Add a column      | `ALTER TABLE t ADD COLUMN c type;`                |
| Add many columns  | `ALTER TABLE t ADD COLUMN ..., ADD COLUMN ...;`   |
| Drop a column     | `ALTER TABLE t DROP COLUMN c;`                    |
| Rename a column   | `ALTER TABLE t RENAME COLUMN old TO new;`         |
| Rename a table    | `ALTER TABLE t RENAME TO new_name;`               |
| Change a type     | `ALTER TABLE t ALTER COLUMN c TYPE new_type;`     |
| Set a default     | `ALTER TABLE t ALTER COLUMN c SET DEFAULT value;` |
| Remove a default  | `ALTER TABLE t ALTER COLUMN c DROP DEFAULT;`      |
| Add `NOT NULL`    | `ALTER TABLE t ALTER COLUMN c SET NOT NULL;`      |
| Remove `NOT NULL` | `ALTER TABLE t ALTER COLUMN c DROP NOT NULL;`     |

### The starting table

```sql
CREATE TABLE movies (
  movie_id SERIAL PRIMARY KEY,
  title VARCHAR(200) NOT NULL,
  release_date INTEGER
);
```

The table starts with **3 columns**. All `ALTER TABLE` steps below change this
same table. Think of each step as one small change you can read and review.

---

## 4. Adding Columns

### Add one column

```sql
ALTER TABLE movies
ADD COLUMN director VARCHAR(100);
```

Existing rows get `NULL` in the new column.

### Add many columns in one statement

```sql
ALTER TABLE movies
ADD COLUMN budget DECIMAL(12, 2),
ADD COLUMN box_office DECIMAL(12, 2);
```

- Write `ADD COLUMN` once for each column.
- Separate them with commas.
- One statement is cleaner than two separate `ALTER TABLE` statements.

### Add a column with a default

```sql
ALTER TABLE movies
ADD COLUMN rating VARCHAR(10) DEFAULT 'pg-13';
```

- Existing rows get the default `'pg-13'` in `rating`.
- New rows also get `'pg-13'` if the `INSERT` does not give `rating`.

### Add a `NOT NULL` column with a default

```sql
ALTER TABLE movies
ADD COLUMN duration_minutes INTEGER NOT NULL DEFAULT 120;
```

- A `NOT NULL` column **needs** a default when the table has rows.
- Without a default, PostgreSQL cannot fill existing rows and stops with an
  error.
- With a default, all existing rows get `120` and the rule is satisfied.

---

## 5. Dropping Columns

### Drop one column

```sql
ALTER TABLE movies
DROP COLUMN budget;
```

The `budget` column and all its data are removed. There is **no undo**.

### Drop many columns

```sql
ALTER TABLE movies
DROP COLUMN box_office,
DROP COLUMN duration_minutes;
```

- Write `DROP COLUMN` once for each column.
- Separate them with commas.

### Drop with `CASCADE`

```sql
ALTER TABLE movies
DROP COLUMN director CASCADE;
```

`CASCADE` also removes other objects that depend on the column, like a view or
an index. Without `CASCADE`, PostgreSQL refuses the drop if something depends
on the column.

> **⚠️ Important:** `CASCADE` can remove objects you did not plan to remove.
> Check what depends on the column first.

### What the `movies` table looks like after Section 4 and 5

| Step                                  | Columns added / removed             |
| ------------------------------------- | ----------------------------------- |
| Start                                 | `movie_id`, `title`, `release_date` |
| Add `director`                        | + `director`                        |
| Add `budget`, `box_office`            | + two columns                       |
| Add `rating` (`DEFAULT 'pg-13'`)      | + `rating`                          |
| Add `duration_minutes`                | + `duration_minutes`                |
| Drop `budget`                         | − `budget`                          |
| Drop `box_office`, `duration_minutes` | − two columns                       |
| Drop `director CASCADE`               | − `director`                        |

After these steps: `movie_id`, `title`, `release_date`, `rating`.

---

## 6. Renaming Columns and Tables

### Rename a column

```sql
ALTER TABLE movies
RENAME release_date TO release_year;
```

- The name `release_date` was too long. `release_year` says the same thing
  more clearly.
- `RENAME` is very fast. Only the name in the catalog changes. No row is
  rewritten.
- **It breaks queries** that use the old name. Rename early, before other code
  depends on the name.

### Rename the whole table

```sql
ALTER TABLE movies
RENAME TO films;
```

Then with the `films` table:

```sql
ALTER TABLE films
RENAME TO movies;
```

- `RENAME TO` changes the table name.
- After the rename, every later query must use the new name (`films`).
- Renaming back to `movies` keeps the rest of the script working.

---

## 7. Changing a Data Type

Pattern:

```sql
ALTER TABLE table_name
ALTER COLUMN column_name TYPE new_type;
```

### Simple type change

```sql
ALTER TABLE movies
ALTER COLUMN release_year TYPE SMALLINT;
```

- `SMALLINT` holds whole numbers from `-32768` to `32767`. A year fits easily.
- A smaller type uses less space per row.
- PostgreSQL converts the old values to the new type automatically.

### Type change with `USING`

```sql
ALTER TABLE movies
ALTER COLUMN rating TYPE VARCHAR(20)
USING rating::VARCHAR(20);
```

- `USING` tells PostgreSQL **how** to convert each value.
- `rating::VARCHAR(20)` is a cast: read the old value as the new type.
- Use `USING` when the automatic conversion is not possible or not clear.

### Change to a larger number type

```sql
ALTER TABLE movies
ALTER COLUMN release_year TYPE NUMERIC(4, 0);
```

- `NUMERIC(4, 0)` holds 4 digits with 0 digits after the point.
- `0` after the comma means no decimal part.

### Rules to remember

- **Widening** a type (small → big) is usually safe.
- **Shrinking** a type (big → small) can fail if a row has a value that does
  not fit. Fix the data first.
- Changing a type can rewrite the whole table. On a big table, this is slow.
- A failed conversion stops the statement and leaves the table unchanged.

---

## 8. Defaults: `SET DEFAULT` and `DROP DEFAULT`

A default is the value PostgreSQL uses when an `INSERT` does not give one for
that column. It applies to **new rows only**. It does not change existing rows.

### Set a default

```sql
ALTER TABLE movies
ALTER COLUMN rating SET DEFAULT 'Not rated';
```

After this, `INSERT INTO movies (title) VALUES ('Some Film');` gives
`rating = 'Not rated'`.

### Drop a default

```sql
ALTER TABLE movies
ALTER COLUMN rating DROP DEFAULT;
```

- After `DROP DEFAULT`, a missing value in an `INSERT` becomes `NULL`.
- `DROP DEFAULT` does not remove data that already exists.

### Default with an expression

```sql
ALTER TABLE movies
ADD COLUMN added_date DATE DEFAULT CURRENT_DATE;
```

- `CURRENT_DATE` is an expression. It returns today's date.
- It changes each day, so PostgreSQL must write a value into each existing row.

```sql
ALTER TABLE movies
ALTER COLUMN added_date DROP DEFAULT;

ALTER TABLE movies
ALTER COLUMN added_date SET DEFAULT NOW();
```

- `DROP DEFAULT` removes the old default.
- `SET DEFAULT NOW()` sets a new default. `NOW()` returns the current date and
  time. For a `DATE` column, PostgreSQL keeps the date part.

> **💡 Tip:** `CURRENT_DATE` and `NOW()` are **volatile** — their value changes.
> A constant like `'Not rated'` is stored once in the catalog, so adding it to a
> big table is much faster.

---

## 9. `NOT NULL`: Adding and Dropping the Rule

`NOT NULL` means the column must always have a value.

### Add the rule

```sql
ALTER TABLE movies
ALTER COLUMN rating SET NOT NULL;
```

This fails if **any** existing row has `NULL` in that column. The error looks
like:

```text
column "rating" of relation "movies" contains null values
```

That error is useful. It protects you from hiding missing data.

### Remove the rule

```sql
ALTER TABLE movies
ALTER COLUMN rating DROP NOT NULL;
```

After this, `NULL` is allowed in `rating` again. Existing values do not change.

> **Note:** In `day-3.sql`, the line
> `ALTER TABLE movies ALTER COLUMN film_title SET NOT NULL;` refers to a
> column named `film_title`. The table has no `film_title` column (it has
> `title`). That line fails with "column does not exist". Change `film_title`
> to `title` if you want it to run.

---

## 10. Safe Workflow: Fix Data Before Adding a Rule

A table can already hold bad data (`NULL` values). Add the rule in **four
steps**, not one. `day-3.sql` shows this with `director`.

### Step 1 — Add the column (nullable)

```sql
ALTER TABLE movies
ADD COLUMN director VARCHAR(100);
```

The column starts as `NULL` for all rows.

### Step 2 — Try an `INSERT` that leaves it empty

```sql
INSERT INTO movies (title, release_year) VALUES
('Avengers Dooms  Day', 2026);
```

This row has `director = NULL`, just like a real user who did not give one.

### Step 3 — Fill the `NULL` values

```sql
UPDATE movies
SET director = 'Unknown'
WHERE director IS NULL;
```

Now no row has `NULL` in `director`.

### Step 4 — Add the `NOT NULL` rule

```sql
ALTER TABLE movies
ALTER COLUMN director SET NOT NULL;
```

The rule succeeds because the data is clean.

### Step 5 — Add a default so future rows are easy

```sql
ALTER TABLE movies
ALTER COLUMN director SET DEFAULT 'unknown';

ALTER TABLE movies
ALTER COLUMN director SET NOT NULL;
```

Now a new row that does not give `director` gets `'unknown'` automatically,
and the `NOT NULL` rule still holds.

> **Rule to remember:** `ADD COLUMN` → `UPDATE` the `NULL`s → `SET NOT NULL`.
> Never skip the middle step on a table that already has rows.

---

## 11. Part 2 — `CASE` Expressions

`CASE` adds **conditional logic** to SQL. It works like `if / else if / else`.

```sql
CASE
  WHEN condition1 THEN result1
  WHEN condition2 THEN result2
  ELSE result_default
END
```

### How it works

| Part       | Meaning                                        |
| ---------- | ---------------------------------------------- |
| `CASE`     | Start the expression                           |
| `WHEN ...` | A condition to test                            |
| `THEN ...` | The value to return when the condition is true |
| `ELSE ...` | The value when no condition is true (optional) |
| `END`      | Close the expression. Do not forget it.        |

Rules:

- PostgreSQL checks `WHEN` lines **from top to bottom**.
- The **first** true condition wins. Later lines are not checked.
- If no condition is true and there is no `ELSE`, the result is `NULL`.
- `CASE` can go in `SELECT`, `WHERE`, `ORDER BY`, `GROUP BY`, an aggregate, an
  `UPDATE`, and an `INSERT`.

---

## 12. `CASE` in `SELECT`

### Sample data: `viewer_activity`

```sql
CREATE TABLE viewer_activity (
  activity_id SERIAL PRIMARY KEY,
  user_id INTEGER,
  movie_id INTEGER,
  watch_percentage INTEGER,
  watched_date DATE
);

INSERT INTO viewer_activity (user_id, movie_id, watch_percentage, watched_date) VALUES
(1, 101, 100, '2025-01-01'),
(2, 102, 45, '2025-01-02'),
(3, 103, 75, '2025-01-02'),
(4, 104, 20, '2025-01-03'),
(5, 105, 90, '2025-01-03');
```

### Categorise each row

```sql
SELECT
  activity_id,
  user_id,
  watch_percentage,
  CASE
    WHEN watch_percentage >= 90 THEN 'Completed'
    WHEN watch_percentage >= 50 THEN 'Partial'
    WHEN watch_percentage >= 20 THEN 'Started'
    ELSE 'Barely Watched'
  END AS view_status
FROM viewer_activity;
```

**Result:**

| activity_id | user_id | watch_percentage | view_status |
| ----------- | ------- | ---------------- | ----------- |
| 1           | 1       | 100              | Completed   |
| 2           | 2       | 45               | Started     |
| 3           | 3       | 75               | Partial     |
| 4           | 4       | 20               | Started     |
| 5           | 5       | 90               | Completed   |

Read the logic:

- `100` → `>= 90` → `Completed`.
- `45` → not `>= 90`, not `>= 50`, but `>= 20` → `Started`.
- `20` → `>= 20` → `Started`.
- `90` → `>= 90` → `Completed`.

> **Note:** The order of `WHEN` lines matters. Put the highest range first.
> If `>= 20` came first, `100` would also match it and return `Started`.

---

## 13. `CASE` in `WHERE`

`CASE` in `WHERE` must return a **true / false** value.

### Sample data: `platform_movies`

```sql
CREATE TABLE platform_movies (
  movie_id SERIAL PRIMARY KEY,
  title VARCHAR(200),
  genre VARCHAR(50),
  rating DECIMAL(3, 1),
  release_year INTEGER,
  content_rating VARCHAR(10)
);

INSERT INTO platform_movies (title, genre, rating, release_year, content_rating) VALUES
('Stellar Voyage', 'Sci-Fi', 8.7, 2023, 'PG-13'),
('Dark Alley', 'Thriller', 7.2, 2022, 'R'),
('Laugh Factory', 'Comedy', 6.5, 2024, 'PG'),
('Epic Quest', 'Fantasy', 9.1, 2023, 'PG-13'),
('True Crime Story', 'Documentary', 8.0, 2024, 'R');
```

### Different rules per genre

```sql
SELECT title, genre, rating FROM platform_movies WHERE
CASE
  WHEN genre = 'Documentary' THEN rating >= 7.5
  WHEN genre = 'Comedy' THEN rating >= 6.0
  ELSE rating >= 8.0
END;
```

This reads as:

- Documentary: keep only if `rating >= 7.5`.
- Comedy: keep only if `rating >= 6.0`.
- Everything else: keep only if `rating >= 8.0`.

**Result (4 rows):**

| title            | genre       | rating |
| ---------------- | ----------- | ------ |
| Stellar Voyage   | Sci-Fi      | 8.7    |
| Epic Quest       | Fantasy     | 9.1    |
| True Crime Story | Documentary | 8.0    |
| Laugh Factory    | Comedy      | 6.5    |

`Dark Alley` (Thriller, 7.2) is left out because `7.2 < 8.0`.

> **Tip:** This works, but it is hard to read. A simpler form is often
> `WHERE (genre = 'Documentary' AND rating >= 7.5) OR (genre = 'Comedy' AND rating >= 6.0) ...`.
> Use `CASE` in `WHERE` only when it makes the rule clearer.

---

## 14. `CASE` in `ORDER BY`

`CASE` can return a **sort key**.

```sql
SELECT title, genre, rating FROM platform_movies ORDER BY
CASE
  WHEN genre = 'Fantasy' THEN 1
  WHEN genre = 'Sci-Fi' THEN 2
  WHEN genre = 'Thriller' THEN 3
  ELSE 4
END,
rating DESC;
```

This sorts by a custom genre order, then by rating high to low inside each
genre.

**Result:**

| title            | genre       | rating |
| ---------------- | ----------- | ------ |
| Epic Quest       | Fantasy     | 9.1    |
| Stellar Voyage   | Sci-Fi      | 8.7    |
| Dark Alley       | Thriller    | 7.2    |
| True Crime Story | Documentary | 8.0    |
| Laugh Factory    | Comedy      | 6.5    |

- Fantasy (1) first, Sci-Fi (2), Thriller (3), then everything else (4).
- Inside "everything else", `rating DESC` puts `8.0` before `6.5`.

---

## 15. `CASE` with Aggregations

### Count rows by condition

```sql
SELECT
  COUNT(*) AS total_movies,
  COUNT(CASE WHEN rating >= 8.0 THEN 1 END) AS highly_rated,
  COUNT(CASE WHEN rating < 7.0 THEN 1 END) AS low_rated,
  COUNT(CASE WHEN content_rating = 'R' THEN 1 END) AS mature_content
FROM platform_movies;
```

Why it works:

- The `CASE` returns `1` when the condition is true.
- The `CASE` returns `NULL` when the condition is false (no `ELSE`).
- `COUNT(column)` **skips `NULL`**. So only the `1` values are counted.

**Result:**

| total_movies | highly_rated | low_rated | mature_content |
| ------------ | ------------ | --------- | -------------- |
| 5            | 3            | 1         | 2              |

> **Tip:** This is a common pattern: "count how many rows match a rule" inside
> one query. It saves several separate `SELECT COUNT(*) ... WHERE ...` queries.

### Average per group with `CASE`

```sql
SELECT
  content_rating,
  ROUND(AVG(CASE WHEN genre = 'Sci-Fi' THEN rating END), 1) AS avg_scifi_rating,
  ROUND(AVG(CASE WHEN genre = 'Comedy' THEN rating END), 1) AS avg_comedy_rating,
  ROUND(AVG(rating), 1) AS overall_rating
FROM platform_movies
GROUP BY content_rating;
```

- `CASE WHEN genre = 'Sci-Fi' THEN rating END` gives `rating` for Sci-Fi rows
  and `NULL` for other rows.
- `AVG` skips `NULL`, so `avg_scifi_rating` only uses Sci-Fi rows.
- `GROUP BY content_rating` makes one result row for each content rating.

**Result:**

| content_rating | avg_scifi_rating | avg_comedy_rating | overall_rating |
| -------------- | ---------------- | ----------------- | -------------- |
| PG-13          | 8.7              | NULL              | 8.9            |
| R              | NULL             | NULL              | 7.6            |
| PG             | NULL             | 6.5               | 6.5            |

(`avg_scifi_rating` for PG-13 = 8.7; overall = (8.7 + 9.1) / 2 = 8.9.)

---

## 16. Nested `CASE`

A `CASE` can go **inside** another `CASE`. This gives multi-level rules.

```sql
SELECT title, genre, rating, release_year,
CASE
  WHEN rating >= 8.5 THEN
    CASE
      WHEN release_year >= 2024 THEN 'Trending Masterpiece'
      WHEN release_year >= 2022 THEN 'Recent Classic'
      ELSE 'Timeless Gem'
    END
  WHEN rating >= 7.0 THEN
    CASE
      WHEN genre IN ('Sci-Fi', 'Fantasy') THEN 'Solid Genre Pick'
      ELSE 'Good Watch'
    END
  ELSE 'Filler Content'
END AS platform_tag
FROM platform_movies;
```

Read it in two layers:

1. **Outer `CASE`**: is the rating high, medium, or low?
2. **Inner `CASE`**: inside the high or medium group, use the year or genre to
   pick a more exact label.

**Result:**

| title            | genre       | rating | release_year | platform_tag   |
| ---------------- | ----------- | ------ | ------------ | -------------- |
| Stellar Voyage   | Sci-Fi      | 8.7    | 2023         | Recent Classic |
| Dark Alley       | Thriller    | 7.2    | 2022         | Good Watch     |
| Laugh Factory    | Comedy      | 6.5    | 2024         | Filler Content |
| Epic Quest       | Fantasy     | 9.1    | 2023         | Recent Classic |
| True Crime Story | Documentary | 8.0    | 2024         | Good Watch     |

- `Stellar Voyage` (8.7, 2023) → high rating, year `>= 2022` → `Recent Classic`.
- `Dark Alley` (7.2) → medium rating, genre Thriller → `Good Watch`.
- `Laugh Factory` (6.5) → low rating → `Filler Content`.
- `True Crime Story` (8.0, 2024) → 8.0 is **not** `>= 8.5`, so it uses the
  second branch: medium rating, genre Documentary → `Good Watch`.

> **Tip:** Keep nesting shallow. If you need three or four levels, consider
> `CASE` in a separate query or a lookup table. Deep nesting is hard to read
> and hard to test.

---

## 17. `CASE` with `UPDATE` and `INSERT`

### `CASE` in `UPDATE`

First, `day-3.sql` widens `content_rating` so the new labels fit:

```sql
ALTER TABLE platform_movies
ALTER COLUMN content_rating TYPE VARCHAR(20);
```

Then update rows with different values per row:

```sql
UPDATE platform_movies
SET content_rating =
CASE
  WHEN rating >= 8.0 AND content_rating = 'R' THEN 'R - Premium'
  WHEN rating < 6.5 THEN content_rating || ' - Limited'
  ELSE content_rating
END;
```

- Each row is tested by the `CASE`.
- `content_rating || ' - Limited'` joins text with the `||` operator.
- The `ELSE` keeps the old value. This is important: without it, rows that
  match no condition would become `NULL`.

Verify:

```sql
SELECT title, rating, content_rating FROM platform_movies;
```

**Result after the update:**

| title            | rating | content_rating |
| ---------------- | ------ | -------------- |
| Stellar Voyage   | 8.7    | PG-13          |
| Dark Alley       | 7.2    | R - Premium    |
| Laugh Factory    | 6.5    | PG             |
| Epic Quest       | 9.1    | PG-13          |
| True Crime Story | 8.0    | R - Premium    |

- `Dark Alley` (7.2, R) and `True Crime Story` (8.0, R) match the first rule.
- `Laugh Factory` is 6.5, not `< 6.5`, so it stays `PG`.
- The others stay the same.

> **⚠️ Note:** `day-3.sql` uses `content_rating = 'R'` (upper case). If a row
> stores `'r'` (lower case), this rule will not match. Text comparison in
> PostgreSQL is case-sensitive. Use `UPPER(content_rating) = 'R'` if case may
> vary.

### `CASE` in `INSERT`

The `CASE` can calculate a value before it is inserted:

```sql
INSERT INTO platform_movies (title, genre, rating, release_year, content_rating) VALUES
('New Action Film', 'Action', 7.5, 2025,
  CASE
    WHEN 7.5 >= 8.0 THEN 'Premium'
    ELSE 'Standard'
  END
);
```

- `7.5 >= 8.0` is false, so the row gets `'Standard'`.
- `CASE` in `VALUES` can only see the literal values in the statement. It
  cannot see other rows.

> **💡 Tip from the SQL file:** In an application, do not hard-code the `7.5`.
> Use the parameter you already have, for example
> `CASE WHEN $3 >= 8.0 THEN 'Premium' ELSE 'Standard' END`. This keeps the
> logic correct for every value.

---

## 18. Full Walkthrough

`day-3.sql` in the order it runs:

```
┌──────────────────────────┐
│ CREATE DATABASE movie_db │  New database for Day 3
└────────────┬─────────────┘
             ▼
┌──────────────────────────┐
│ CREATE TABLE movies      │  3 columns: movie_id, title, release_date
└────────────┬─────────────┘
             ▼
┌──────────────────────────┐
│ ALTER TABLE (many steps) │  Add, drop, rename, change types,
│                          │  set defaults, add/drop NOT NULL
└────────────┬─────────────┘
             ▼
┌──────────────────────────┐
│ CREATE viewer_activity   │  CASE in SELECT (simple)
└────────────┬─────────────┘
             ▼
┌──────────────────────────┐
│ CREATE platform_movies   │  CASE in SELECT, WHERE, ORDER BY,
│                          │  aggregates, nested CASE,
│                          │  UPDATE, INSERT
└────────────┬─────────────┘
             ▼
         CASE examples complete
```

### `movies` table: start and changes

| Step                                                            | Result                                             |
| --------------------------------------------------------------- | -------------------------------------------------- |
| `CREATE TABLE movies`                                           | `movie_id`, `title`, `release_date`                |
| `ADD COLUMN director`                                           | + `director`                                       |
| `ADD COLUMN budget, box_office`                                 | + two `DECIMAL(12, 2)` columns                     |
| `ADD COLUMN rating DEFAULT 'pg-13'`                             | + `rating`                                         |
| `ADD COLUMN duration_minutes NOT NULL DEFAULT 120`              | + `duration_minutes`                               |
| `DROP COLUMN budget`                                            | − `budget`                                         |
| `DROP COLUMN box_office, duration_minutes`                      | − two columns                                      |
| `DROP COLUMN director CASCADE`                                  | − `director`                                       |
| `RENAME release_date TO release_year`                           | `release_date` → `release_year`                    |
| `ALTER COLUMN release_year TYPE SMALLINT`                       | type → `SMALLINT`                                  |
| `ALTER COLUMN rating TYPE VARCHAR(20) USING ...`                | type → `VARCHAR(20)`                               |
| `ALTER COLUMN release_year TYPE NUMERIC(4, 0)`                  | type → `NUMERIC(4, 0)`                             |
| `ALTER COLUMN rating SET DEFAULT 'Not rated'`                   | default → `'Not rated'`                            |
| `ALTER COLUMN rating DROP DEFAULT`                              | no default                                         |
| `ADD COLUMN added_date DATE DEFAULT CURRENT_DATE`               | + `added_date` with today's date                   |
| `ALTER COLUMN added_date DROP DEFAULT`                          | no default                                         |
| `ALTER COLUMN added_date SET DEFAULT NOW()`                     | default → `NOW()`                                  |
| `ALTER COLUMN film_title SET NOT NULL`                          | **fails** — no `film_title` column (see Section 9) |
| `ALTER COLUMN rating DROP NOT NULL`                             | `rating` can be `NULL`                             |
| `ADD COLUMN director` (again)                                   | + `director`                                       |
| `INSERT INTO movies (...)`                                      | 1 row with `director = NULL`                       |
| `UPDATE movies SET director = 'Unknown' WHERE director IS NULL` | fills the `NULL`                                   |
| `ALTER COLUMN director SET NOT NULL`                            | `director` must have a value                       |
| `ALTER COLUMN director SET DEFAULT 'unknown'`                   | default → `'unknown'`                              |
| `ALTER COLUMN director SET NOT NULL`                            | rule already set (safe to repeat)                  |
| `RENAME TO films`                                               | table name → `films`                               |
| `RENAME TO movies`                                              | table name → `movies`                              |

### Check the final `movies` columns

```sql
\d movies
```

You should see the columns `movie_id`, `title`, `release_year`, `rating`,
`added_date`, and `director` with their final types and defaults.

---

## 19. Common Mistakes

| Mistake                                                       | Result                             | Fix                                                         |
| ------------------------------------------------------------- | ---------------------------------- | ----------------------------------------------------------- |
| Adding `NOT NULL` column with no default on a table with rows | Error: column contains null values | Add a `DEFAULT`, or fill the values first                   |
| `ADD COLUMN ... NOT NULL` without `DEFAULT`                   | Fails on non-empty tables          | Use `DEFAULT`, or add nullable then fill then set rule      |
| Dropping a column by mistake                                  | Data is gone; no undo              | Check the name before running. Use a transaction if unsure. |
| `DROP COLUMN ... CASCADE` without checking                    | Removes dependent views or indexes | Check dependencies first                                    |
| Forgetting `END` in `CASE`                                    | Syntax error                       | Close every `CASE` with `END`                               |
| Wrong order of `WHEN` lines in `CASE`                         | Wrong label for a row              | Put the narrowest or highest range first                    |
| No `ELSE` in `CASE`                                           | Rows with no match become `NULL`   | Add `ELSE` when a fallback value is needed                  |
| `UPDATE` with `CASE` and no `ELSE`                            | Unmatched rows set to `NULL`       | Add `ELSE column_name` to keep the old value                |
| `ALTER COLUMN ... TYPE` too small for existing data           | Error: value too long              | Shorten the data first, then change the type                |
| Running the script twice                                      | "already exists" errors            | Use a fresh database, or drop the objects first             |
| Column name typo (`film_title` instead of `title`)            | Error: column does not exist       | Copy names from the table exactly                           |
| `CASE` text comparison with wrong case (`'R'` vs `'r'`)       | Row does not match                 | Use `UPPER(...)` or store the case you compare with         |

---

## 20. Practice Exercises

Try these on the tables from `day-3.sql`. Answers are in Section 21.

1. **Add a column.** Add `language VARCHAR(30)` to `movies` with default
   `'English'`.
2. **Drop a column.** Remove `added_date` from `movies`.
3. **Rename.** Rename `movies.title` to `film_title`.
4. **Change a type.** Change `movies.rating` from `VARCHAR(20)` to
   `VARCHAR(10)`. Will it work? Say why.
5. **Default.** Set the default of `movies.language` to `'Hindi'`. Then remove
   the default.
6. **`NOT NULL` workflow.** `movies.language` has some `NULL` rows. Write the
   three steps to make it `NOT NULL` safely.
7. **`CASE` in `SELECT`.** In `viewer_activity`, label each row:
   `watch_percentage = 100` → `'Finished'`, `>= 50` → `'Halfway'`, else
   `'Just Started'`.
8. **`CASE` in `WHERE`.** In `platform_movies`, return rows where:
   `genre = 'Fantasy'` with any rating, OR `rating >= 8.0` for other genres.
9. **`CASE` in `ORDER BY`.** Sort `platform_movies` by `rating` from high to
   low, but put `'Comedy'` rows last.
10. **`CASE` with aggregate.** Count rows in `platform_movies` where
    `release_year >= 2024`.
11. **Nested `CASE`.** Label `platform_movies` rows:
    - `rating >= 8.5` and `content_rating = 'PG-13'` → `'Top Family'`
    - `rating >= 8.5` and otherwise → `'Top Mature'`
    - `rating >= 7.0` → `'Good'`
    - otherwise → `'Low'`
12. **`CASE` with `UPDATE`.** In `viewer_activity`, add a column
    `status VARCHAR(20)`. Then `UPDATE` it using the labels from Exercise 7.

---

## 21. Answers

### 1. Add a column

```sql
ALTER TABLE movies
ADD COLUMN language VARCHAR(30) DEFAULT 'English';
```

### 2. Drop a column

```sql
ALTER TABLE movies
DROP COLUMN added_date;
```

### 3. Rename

```sql
ALTER TABLE movies
RENAME COLUMN title TO film_title;
```

### 4. Change a type

```sql
ALTER TABLE movies
ALTER COLUMN rating TYPE VARCHAR(10);
```

This works **only if** every existing `rating` value has 10 characters or
fewer. `'Not rated'` and `'pg-13'` fit. If a row holds `'Not rated yet'`
(13 characters), the change fails.

### 5. Default

```sql
ALTER TABLE movies
ALTER COLUMN language SET DEFAULT 'Hindi';

ALTER TABLE movies
ALTER COLUMN language DROP DEFAULT;
```

### 6. `NOT NULL` workflow

```sql
-- Step 1: fill the NULL values
UPDATE movies
SET language = 'English'
WHERE language IS NULL;

-- Step 2: set a default for new rows
ALTER TABLE movies
ALTER COLUMN language SET DEFAULT 'English';

-- Step 3: add the rule
ALTER TABLE movies
ALTER COLUMN language SET NOT NULL;
```

### 7. `CASE` in `SELECT`

```sql
SELECT activity_id, watch_percentage,
CASE
  WHEN watch_percentage = 100 THEN 'Finished'
  WHEN watch_percentage >= 50 THEN 'Halfway'
  ELSE 'Just Started'
END AS progress
FROM viewer_activity;
```

Results: 100 → `Finished`, 45 → `Just Started`, 75 → `Halfway`,
20 → `Just Started`, 90 → `Halfway`.

### 8. `CASE` in `WHERE`

```sql
SELECT title, genre, rating
FROM platform_movies
WHERE CASE
  WHEN genre = 'Fantasy' THEN TRUE
  ELSE rating >= 8.0
END;
```

Returns `Epic Quest` (Fantasy) and `Stellar Voyage` (8.7) and
`True Crime Story` (8.0).

### 9. `CASE` in `ORDER BY`

```sql
SELECT title, genre, rating
FROM platform_movies
ORDER BY
  CASE WHEN genre = 'Comedy' THEN 1 ELSE 0 END,
  rating DESC;
```

Comedy rows get key `1`, others get `0`, so Comedy goes last.

### 10. `CASE` with aggregate

```sql
SELECT COUNT(CASE WHEN release_year >= 2024 THEN 1 END) AS recent_releases
FROM platform_movies;
```

Result: `2` (`Laugh Factory`, `True Crime Story`).

### 11. Nested `CASE`

```sql
SELECT title, rating, content_rating,
CASE
  WHEN rating >= 8.5 THEN
    CASE
      WHEN content_rating = 'PG-13' THEN 'Top Family'
      ELSE 'Top Mature'
    END
  WHEN rating >= 7.0 THEN 'Good'
  ELSE 'Low'
END AS label
FROM platform_movies;
```

Results: `Epic Quest` → `Top Family`; `Dark Alley` → `Good`;
`Stellar Voyage` → `Top Family`; `Laugh Factory` → `Low`;
`True Crime Story` → `Good`.

### 12. `CASE` with `UPDATE`

```sql
ALTER TABLE viewer_activity
ADD COLUMN status VARCHAR(20);

UPDATE viewer_activity
SET status = CASE
  WHEN watch_percentage = 100 THEN 'Finished'
  WHEN watch_percentage >= 50 THEN 'Halfway'
  ELSE 'Just Started'
END;
```

---

## 22. Quick Summary

- `ALTER TABLE` changes structure: add, drop, rename columns, change types, set
  defaults, add or drop `NOT NULL`.
- Add many columns in one `ALTER TABLE` statement with commas.
- `ADD COLUMN ... NOT NULL` on a table with rows needs a `DEFAULT`.
- `DROP COLUMN` has no undo. `CASCADE` also drops dependent objects.
- `RENAME` is fast and breaks code that uses the old name.
- `ALTER COLUMN ... TYPE` may need `USING` and may fail if old data does not
  fit the new type.
- `DEFAULT` only applies to new rows. It does not change existing rows.
- Safe `NOT NULL` habit: add nullable → fill `NULL`s → `SET NOT NULL`.
- `CASE` works like `if / else`. The first true `WHEN` wins.
- `CASE` goes in `SELECT`, `WHERE`, `ORDER BY`, aggregates, `UPDATE`, and
  `INSERT`.
- Use `COUNT(CASE WHEN ... THEN 1 END)` to count rows that match a rule.
- Nested `CASE` handles multi-level rules. Keep it shallow.
- Always close `CASE` with `END`, and add `ELSE` when a fallback is needed.

> **Next:** practise the same `ALTER TABLE` and `CASE` ideas in your own
> database. Start with a small table, change it step by step, and check the
> result after each statement.
