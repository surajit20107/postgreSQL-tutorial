# 🎬 Streaming Platform — Mini SQL Project

> A tiny PostgreSQL project made to **teach** PostgreSQL.
> Read the SQL file top to bottom. Every line has a purpose.

<p>
  <img alt="PostgreSQL" src="https://img.shields.io/badge/PostgreSQL-12%2B-336791?style=flat-square&logo=postgresql&logoColor=white">
  <img alt="Level" src="https://img.shields.io/badge/level-beginner-brightgreen?style=flat-square">
  <img alt="Lines" src="https://img.shields.io/badge/SQL-32%20lines-blue?style=flat-square">
  <img alt="License" src="https://img.shields.io/badge/license-not%20set-lightgrey?style=flat-square">
</p>

---

## 📌 What is this project?

This project is **one SQL file**: [`streaming-platform.sql`](streaming-platform.sql).

It starts with the smallest possible table for a streaming service — a user and a name.
Then it **changes** the table, step by step, into a small but realistic user table.

The goal is not to build a full product. The goal is to show you **how a table evolves** in real work:
add columns, add rules, rename things, delete things, and change data types.

This is the normal life of a database table. You will do these steps many times.

---

## 🗂 Table of contents

1. [What you need](#-what-you-need)
2. [Quick start](#-quick-start)
3. [Read the file, step by step](#-read-the-file-step-by-step)
4. [The final table](#-the-final-table)
5. [PostgreSQL concepts in this project](#-postgresql-concepts-in-this-project)
6. [Try it yourself](#-try-it-yourself)
7. [Errors you will meet](#-errors-you-will-meet)
8. [What this project does not cover](#-what-this-project-does-not-cover)
9. [Next steps](#-next-steps)

---

## 🧰 What you need

- PostgreSQL **12 or newer** (11 also works).
- `psql`, the PostgreSQL command-line client.

Check your version:

```bash
psql --version
```

> 💡 **Why PostgreSQL 11+?** From version 11, adding a column with a **constant** default is
> very fast. PostgreSQL saves the default in the system catalog instead of writing it into
> every row. This matters on big tables.

---

## 🚀 Quick start

### 1. Create a database

```bash
createdb streaming_platform
```

### 2. Run the file

```bash
psql -d streaming_platform -f streaming-platform.sql
```

You will see messages like this:

```text
CREATE TABLE
ALTER TABLE
ALTER TABLE
...
```

Each message is the result of one statement. `CREATE TABLE` for the first line,
`ALTER TABLE` for every change after it.

### 3. Look at the result

```bash
psql -d streaming_platform -c "\d streaming_users"
```

`\d` is a `psql` command. It shows the columns, the types and the rules of a table.

---

## 🔍 Read the file, step by step

The file has **seven** statements. Here is what each one does and why. Step 8 summarises the result.

> ⚠️ **Run the file only one time.** The script is not idempotent.
> "Idempotent" means you can run it again with no error. This script cannot.
> A second run gives `relation "streaming_users" already exists`.

---

### Step 1 — Start with a basic table

```sql
CREATE TABLE streaming_users (
  user_id SERIAL PRIMARY KEY,
  username VARCHAR(50)
);
```

| Piece                  | Meaning                                                                                         |
| ---------------------- | ----------------------------------------------------------------------------------------------- |
| `streaming_users`      | The table name. Use a clear, plural name.                                                       |
| `user_id`              | The column that identifies each row.                                                            |
| `SERIAL`               | A shortcut: create an integer column, plus a sequence that gives the next number automatically. |
| `PRIMARY KEY`          | The rule "this column is unique and never NULL". One primary key per table.                     |
| `username VARCHAR(50)` | Text with a maximum of 50 characters.                                                           |

**Mental model:** at this point the table has only two facts about a user: an ID and a name.
No email. No plan. That is on purpose. We add them next.

---

### Step 2 — Expand the structure

```sql
ALTER TABLE streaming_users
ADD COLUMN email VARCHAR(100),
ADD COLUMN signup_date DATE DEFAULT CURRENT_DATE,
ADD COLUMN subscription_type VARCHAR(20) DEFAULT 'free';
```

`ALTER TABLE` changes a table that already has rows. Here we add three columns in **one**
statement, separated by commas. One statement is faster and easier to roll back than three.

| New column          | Type           | Default        | Why                                |
| ------------------- | -------------- | -------------- | ---------------------------------- |
| `email`             | `VARCHAR(100)` | none           | Contact address for the user.      |
| `signup_date`       | `DATE`         | `CURRENT_DATE` | The day the row was created.       |
| `subscription_type` | `VARCHAR(20)`  | `'free'`       | Most users start on the free plan. |

> 💡 **Two kinds of default.** `'free'` is a **constant**. PostgreSQL stores it once in the
> catalog, so the change is cheap. `CURRENT_DATE` is **volatile** — it changes each day —
> so PostgreSQL must write a value into each existing row. Both are fine here. On a table
> with 50 million rows, the difference is large.

---

### Step 3 — Make email required

```sql
ALTER TABLE streaming_users
ALTER COLUMN email SET NOT NULL;
```

A `NOT NULL` rule says: this column must always have a value.

We did not write `NOT NULL` in Step 2. Why? Because a table can be empty in one database and
full in another. Here is the safe habit:

1. Add the column, **nullable**.
2. Fill the missing values.
3. Then add the rule.

If you add `NOT NULL` while some rows hold `NULL`, PostgreSQL stops with an error.
That error is a **good** thing. It protects your data.

---

### Step 4 — Add payment information

```sql
ALTER TABLE streaming_users
ADD COLUMN payment_method VARCHAR(50),
ADD COLUMN last_payment_date DATE;
```

Two more columns. No defaults, so both start as `NULL` for existing rows.
`NULL` means "we do not know", and that is the true state for a free user.

---

### Step 5 — Rename for clarity

```sql
ALTER TABLE streaming_users
RENAME COLUMN subscription_type TO plan_type;
```

The name `subscription_type` was long. `plan_type` is shorter and means the same thing.

> ⚠️ **A rename breaks code.** Every query, view or application that uses the old name
> stops working. Rename early, before other people depend on the name.

`RENAME COLUMN` is cheap: PostgreSQL only changes a name in the catalog. No row is touched.

---

### Step 6 — Drop a column

```sql
ALTER TABLE streaming_users
DROP COLUMN payment_method;
```

We added this column in Step 4, then removed it. That is not a mistake — it shows a real
decision: we do not want to store card details here.

> 🔐 **Security lesson.** Card data needs special handling. Most teams never store it.
> They store a token from a payment provider instead.

> 💡 `DROP COLUMN` is fast. But the disk space of the old column stays until the table is
> rewritten. Also, the data is gone. There is no undo for a committed `DROP`.

---

### Step 7 — Change a data type

```sql
ALTER TABLE streaming_users
ALTER COLUMN username TYPE VARCHAR(30);
```

We make the text column smaller: 50 characters → 30 characters. This is a small
optimization: a tighter limit says what a real username should be.

> ⚠️ **Shrinking a type can fail.** If an existing row has a 40-character username,
> PostgreSQL refuses the change and says the value is too long. Shorten the data first:
>
> ```sql
> UPDATE streaming_users
> SET username = LEFT(username, 30)
> WHERE length(username) > 30;
> ```

---

### Step 8 — The result (summary)

After all seven statements, the table has **six** columns:

`user_id`, `username`, `email`, `signup_date`, `plan_type`, `last_payment_date`.

Two columns we created are gone or changed: `subscription_type` became `plan_type`,
and `payment_method` was dropped.

---

## 📋 The final table

| Column              | Type                 | Rule                      | Default        | Notes                             |
| ------------------- | -------------------- | ------------------------- | -------------- | --------------------------------- |
| `user_id`           | `integer` (`SERIAL`) | `PRIMARY KEY`, `NOT NULL` | next number    | The identity of the row.          |
| `username`          | `varchar(30)`        | —                         | —              | Was `varchar(50)`.                |
| `email`             | `varchar(100)`       | `NOT NULL`                | —              | Made required in Step 3.          |
| `signup_date`       | `date`               | —                         | `CURRENT_DATE` | The day the user joined.          |
| `plan_type`         | `varchar(20)`        | —                         | `'free'`       | Was `subscription_type`.          |
| `last_payment_date` | `date`               | —                         | —              | `NULL` for a user who never paid. |

---

## 🧠 PostgreSQL concepts in this project

| Concept                         | Where you see it | What to remember                                                     |
| ------------------------------- | ---------------- | -------------------------------------------------------------------- |
| **DDL**                         | Every statement  | DDL = Data Definition Language. It changes _structure_, not rows.    |
| `CREATE TABLE`                  | Step 1           | Makes a new table.                                                   |
| `ALTER TABLE`                   | Steps 2–7        | The main tool for change. It has many sub-commands.                  |
| `ADD COLUMN`                    | Steps 2, 4       | You can add several columns in one statement.                        |
| `ALTER COLUMN ... SET NOT NULL` | Step 3           | Adds a rule. It fails if bad data exists.                            |
| `RENAME COLUMN`                 | Step 5           | Changes a name only. Very fast.                                      |
| `DROP COLUMN`                   | Step 6           | Removes a column and its data. No undo.                              |
| `ALTER COLUMN ... TYPE`         | Step 7           | Changes the type or the size. May need a table rewrite.              |
| `PRIMARY KEY`                   | Step 1           | Unique + not null, in one rule.                                      |
| `SERIAL`                        | Step 1           | Auto-increment integer. Modern form: `GENERATED ALWAYS AS IDENTITY`. |
| `DEFAULT`                       | Steps 2, 4       | A value used when the `INSERT` does not give one.                    |
| `NOT NULL`                      | Step 3           | The column must have a value.                                        |
| `NULL`                          | Steps 4, 6       | Unknown or not set. It is not zero and not empty text.               |
| Types                           | All              | `integer`, `varchar(n)`, `date`. Pick the smallest type that fits.   |

---

## 🧪 Try it yourself

Run these queries in `psql` to see the ideas with your own eyes.

### See the table definition

```sql
\d streaming_users
```

### See the SQL that PostgreSQL would use to rebuild the table

```sql
SELECT column_name, data_type, character_maximum_length,
       is_nullable, column_default
FROM information_schema.columns
WHERE table_name = 'streaming_users'
ORDER BY ordinal_position;
```

`information_schema` is a set of standard views. Every PostgreSQL database has it.
It is the standard, portable way to read table structure.

### Add a user

```sql
INSERT INTO streaming_users (username, email)
VALUES ('ada', 'ada@example.com');
```

Now check the defaults. `signup_date` and `plan_type` filled themselves:

```sql
SELECT * FROM streaming_users;
```

You should see today's date and `free`, because the `INSERT` did not give those columns.

### Break a rule on purpose

```sql
-- Fails: email is NOT NULL
INSERT INTO streaming_users (username) VALUES ('no-email');

-- Fails: username is varchar(30)
INSERT INTO streaming_users (username, email)
VALUES (repeat('a', 31), 'long@example.com');

-- Fails: primary key must be unique
INSERT INTO streaming_users (user_id, username, email)
VALUES (1, 'copy', 'copy@example.com');
```

Read each error message. PostgreSQL names the rule that failed. Learn to read these messages —
they are the best documentation you have.

### Ask for the rules in a table

```sql
SELECT conname, contype, pg_get_constraintdef(oid)
FROM pg_constraint
WHERE conrelid = 'streaming_users'::regclass;
```

This shows the primary key and the not-null rules that PostgreSQL keeps in its catalog.

### Reverse a change

Most `ALTER` steps have a reverse. For example:

```sql
ALTER TABLE streaming_users
ADD COLUMN payment_method VARCHAR(50);   -- undo Step 6 (data is not restored)
```

Do this in a **scratch** database. Practise change and undo until it feels normal.

---

## ⚠️ Errors you will meet

| Error                                                       | Cause                               | Fix                                          |
| ----------------------------------------------------------- | ----------------------------------- | -------------------------------------------- |
| `relation "streaming_users" already exists`                 | You ran the file twice.             | Use a new database, or drop the table first. |
| `column "email" contains null values`                       | Step 3 ran on rows with no email.   | Set the emails first.                        |
| `value too long for type character varying(30)`             | Step 7 ran on a long username.      | Shorten the data, then run Step 7.           |
| `null value in column "email" violates not-null constraint` | An `INSERT` did not give an email.  | Add the email to the `INSERT`.               |
| `duplicate key value violates unique constraint`            | You inserted an existing `user_id`. | Let `SERIAL` choose the number.              |

---

## 🚧 What this project does not cover

A reader should know the limits of this file. It is **one table and only its structure**.

- No `INSERT` data. The table starts empty.
- No `SELECT` queries, no `JOIN`, no `GROUP BY`.
- No other tables — no titles, episodes, watch history or payments.
- No `FOREIGN KEY`. Nothing links to another table yet.
- No indexes beyond the primary key.
- No `DROP TABLE` or `CREATE INDEX`.
- No transactions (`BEGIN` / `COMMIT`) and no `psql` variables.
- No migration tool (Flyway, Liquibase, Alembic).

---

## 🗺 Next steps

A good order to grow this project:

1. **Insert sample data.** Five users, two plans.
2. **Query it.** `SELECT username, plan_type FROM streaming_users WHERE plan_type = 'premium';`
3. **Add a second table.** `plans (plan_id, name, price)`, then a `FOREIGN KEY`
   from `streaming_users.plan_type` to `plans.name`.
4. **Add the content.** `titles` and `episodes` tables.
5. **Add watch history.** A table that connects a user to an episode with a date.
6. **Add indexes.** Learn `EXPLAIN ANALYZE` before and after.
7. **Make the script idempotent.** Try `CREATE TABLE IF NOT EXISTS`
   and `ADD COLUMN IF NOT EXISTS`.

Each step teaches one new idea. Keep the file small and readable.

---

<p align="center">Made for learning. Run it, break it, read the errors, run it again. 🐘</p>
