# 🗄️ SQL Notes — Day 4: Table Relationships

**A beginner-friendly, hands-on guide to SQL relationships using `day-4.sql`**

![Level](https://img.shields.io/badge/Level-Beginner-2ea44f?style=for-the-badge)
![Topic](https://img.shields.io/badge/Topic-Relationships%20%26%20Keys-00758f?style=for-the-badge)
![Day](https://img.shields.io/badge/Day-4-8a2be2?style=for-the-badge)

Day 4 covers the three ways two tables can be linked:

1. **One-to-one** — one row in table A links to **one** row in table B.
2. **One-to-many** — one row in table A links to **many** rows in table B.
3. **Many-to-many** — many rows in A link to many rows in B, through a
   **junction table**.

`day-4.sql` builds a small streaming platform. It uses three pairs of tables to
show each relationship. Each pair also shows a different way to handle a
`DELETE`.

| Relationship | Tables                               | Link column           | On delete  |
| ------------ | ------------------------------------ | --------------------- | ---------- |
| One-to-one   | `stream_users` → `user_preferences`  | `user_id` `UNIQUE`    | `CASCADE`  |
| One-to-many  | `directors` → `director_movies`      | `director_id`         | `RESTRICT` |
| Many-to-many | `actors` ↔ `films` (via `film_cast`) | `actor_id`, `film_id` | `CASCADE`  |

---

## 📑 Table of Contents

1. [What You Will Learn](#1-what-you-will-learn)
2. [What is a Relationship?](#2-what-is-a-relationship)
3. [How to Run the Code](#3-how-to-run-the-code)
4. [The Whole Schema at a Glance](#4-the-whole-schema-at-a-glance)
5. [Part 1 — One-to-One](#5-part-1--one-to-one)
6. [Part 2 — One-to-Many](#6-part-2--one-to-many)
7. [Part 3 — Many-to-Many](#7-part-3--many-to-many)
8. [Combining Tables with `JOIN`](#8-combining-tables-with-join)
9. [`ON DELETE`: `CASCADE`, `RESTRICT`, `SET NULL`](#9-on-delete-cascade-restrict-set-null)
10. [How to Choose a Relationship](#10-how-to-choose-a-relationship)
11. [Full Walkthrough](#11-full-walkthrough)
12. [Common Mistakes](#12-common-mistakes)
13. [Practice Exercises](#13-practice-exercises)
14. [Answers](#14-answers)
15. [Quick Summary](#15-quick-summary)

---

## 1. What You Will Learn

After this guide you will be able to:

- ✅ Explain the three types of table relationships
- ✅ Design a one-to-one link with a `UNIQUE` foreign key
- ✅ Design a one-to-many link with a normal foreign key
- ✅ Design a many-to-many link with a junction table
- ✅ Read an ER diagram (entity-relationship diagram)
- ✅ Use `JOIN` to read data from two or more tables
- ✅ Choose the right `ON DELETE` rule for a foreign key
- ✅ Count rows on each side of a relationship

---

## 2. What is a Relationship?

A **relationship** says that a row in one table belongs to, or is linked to, a
row in another table.

The link is made with a **foreign key**: a column in one table that holds the
`PRIMARY KEY` value of another table.

```
directors                          director_movies
┌────┬──────────────────┐          ┌──────────┬─────────────┬─────────────┐
│ id │ name             │          │ movie_id │ title       │ director_id │
├────┼──────────────────┤          ├──────────┼─────────────┼─────────────┤
│ 1  │ Christopher Nolan│◄─────────┤ 1        │ Inception   │ 1           │
│ 2  │ Greta Gerwig     │◄─────────┤ 2        │ Interstellar│ 1           │
└────┴──────────────────┘          └──────────┴─────────────┴─────────────┘
     PRIMARY KEY                        FOREIGN KEY points to directors.id
```

- `director_movies.director_id` is the **foreign key**.
- `directors.id` is the **primary key** it points to.
- The arrow means "belongs to": each movie belongs to one director.

### Key words

| Word               | Meaning                                                     |
| ------------------ | ----------------------------------------------------------- |
| **Parent table**   | The table that holds the primary key (`directors`).         |
| **Child table**    | The table that holds the foreign key (`director_movies`).   |
| **Foreign key**    | A column that must match a primary key in the parent table. |
| **Junction table** | A table that only exists to link two other tables.          |
| **Cardinality**    | "How many rows link to how many rows" (one, many).          |

---

## 3. How to Run the Code

### Option A: Run in PostgreSQL (recommended)

`day-4.sql` does **not** create a database, so create one first.

```bash
createdb sql_day4
psql -d sql_day4 -f day-4.sql
```

Or open the database, then paste the statements one block at a time:

```bash
psql -d sql_day4
```

> **Tip:** Run the blocks from top to bottom. Each block needs the tables from
> the block before it.

### Option B: Run online (no install)

1. Open [https://www.db-fiddle.com](https://www.db-fiddle.com).
2. Choose **PostgreSQL** as the database.
3. Paste the code into the query editor.
4. Run one statement at a time to see each result.

> **Note:** The script is **not idempotent**. A second run fails with "already
> exists" errors. Start again with a fresh database, or drop the tables first.

### Reset the tables (if you want to start again)

```sql
DROP TABLE IF EXISTS film_cast, films, actors,
                     director_movies, directors,
                     user_preferences, stream_users CASCADE;
```

---

## 4. The Whole Schema at a Glance

```mermaid
erDiagram
    stream_users ||--o| user_preferences : "has one"
    directors ||--o{ director_movies : "directs many"
    actors ||--o{ film_cast : "acts in"
    films ||--o{ film_cast : "has cast"
```

Read the lines like this:

| Symbol | Meaning      |
| ------ | ------------ | ----------- | ----------- |
| `      |              | `           | exactly one |
| `o     | `            | zero or one |
| `o{`   | zero or many |
| `      | {`           | one or many |

So `directors ||--o{ director_movies` reads: **one** director links to **zero
or many** movies.

### Tables and columns

```mermaid
erDiagram
    stream_users {
        SERIAL id PK
        VARCHAR username
        VARCHAR email
    }
    user_preferences {
        SERIAL id PK
        INTEGER user_id FK
        VARCHAR theme
        BOOLEAN autoplay
        VARCHAR subtitle_language
    }
    directors {
        SERIAL id PK
        VARCHAR name
        INTEGER birth_year
        VARCHAR nationality
    }
    director_movies {
        SERIAL movie_id PK
        VARCHAR title
        INTEGER director_id FK
        INTEGER release_year
        DECIMAL budget
    }
    actors {
        SERIAL actor_id PK
        VARCHAR name
        INTEGER birth_year
        VARCHAR country
    }
    films {
        SERIAL film_id PK
        VARCHAR title
        INTEGER release_year
        VARCHAR genre
    }
    film_cast {
        SERIAL cast_id PK
        INTEGER film_id FK
        INTEGER actor_id FK
        VARCHAR character_name
        VARCHAR role_type
    }

    stream_users ||--o| user_preferences : "has one"
    directors ||--o{ director_movies : "directs many"
    actors ||--o{ film_cast : "acts in"
    films ||--o{ film_cast : "has cast"
```

There are two separate "islands" here:

- **Users island:** `stream_users` ↔ `user_preferences`.
- **Movies island:** `directors` → `director_movies`, and
  `actors` ↔ `films`. Note that `director_movies` and `films` are **different
  tables with the same idea**. The file keeps them apart to practise each
  relationship on its own.

---

## 5. Part 1 — One-to-One

### The idea

One **user** has exactly one **preferences** row, and one preferences row
belongs to exactly one user. The two tables match row for row.

```
stream_users                user_preferences
┌────┬──────────────┐      ┌────┬─────────┬───────┐
│ id │ username     │      │ id │ user_id │ theme │
├────┼──────────────┤      ├────┼─────────┼───────┤
│ 1  │ cinephile_jane│─────►│ 1  │ 1       │ dark  │
│ 2  │ binge_watcher │─────►│ 2  │ 2       │ light │
└────┴──────────────┘      └────┴─────────┴───────┘
```

### Diagram

```mermaid
erDiagram
    stream_users ||--o| user_preferences : "has one"
    stream_users {
        SERIAL id PK
        VARCHAR username
        VARCHAR email "UNIQUE"
    }
    user_preferences {
        SERIAL id PK
        INTEGER user_id FK "UNIQUE"
        VARCHAR theme "default Dark"
        BOOLEAN autoplay "default FALSE"
        VARCHAR subtitle_language "default English"
    }
```

The `||--o|` line means: one user has **zero or one** preferences row. A user
can exist before they set preferences.

### Create the tables

```sql
CREATE TABLE stream_users (
  id SERIAL PRIMARY KEY,
  username VARCHAR(50) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE user_preferences (
  id SERIAL PRIMARY KEY,
  user_id INTEGER UNIQUE NOT NULL, -- UNIQUE makes it one-to-one
  theme VARCHAR(20) DEFAULT 'Dark',
  autoplay BOOLEAN DEFAULT FALSE,
  subtitle_language VARCHAR(20) DEFAULT 'English',
  FOREIGN KEY(user_id) REFERENCES stream_users(id) ON DELETE CASCADE
);
```

### Why `UNIQUE` is the whole trick

- A normal foreign key allows the **same** `user_id` many times. That would be
  one-to-many.
- `UNIQUE` on `user_id` says: this value can appear **only once**.
- So one user has at most one preferences row. That is one-to-one.

| Foreign key on `user_id` | Result                        |
| ------------------------ | ----------------------------- |
| No `UNIQUE`              | One-to-many (many prefs rows) |
| With `UNIQUE`            | One-to-one (one prefs row)    |

### Insert data

```sql
INSERT INTO stream_users (username, email) VALUES
('cinephile_jane', 'jane@email.com'),
('binge_watcher_bob', 'bob@email.com');

INSERT INTO user_preferences (user_id, theme, autoplay) VALUES
(1, 'dark', true),
(2, 'light', false);
```

- `id` in `stream_users` starts at `1` because of `SERIAL`.
- The second `INSERT` uses `user_id = 1` and `2` to match those rows.
- `subtitle_language` is not given, so it gets the default `'English'`.

### Read the data

```sql
SELECT * FROM stream_users;
SELECT * FROM user_preferences;
```

| id  | username          | email          |
| --- | ----------------- | -------------- |
| 1   | cinephile_jane    | jane@email.com |
| 2   | binge_watcher_bob | bob@email.com  |

| id  | user_id | theme | autoplay | subtitle_language |
| --- | ------- | ----- | -------- | ----------------- |
| 1   | 1       | dark  | t        | English           |
| 2   | 2       | light | f        | English           |

### Test the rule

This fails, because user `1` already has preferences:

```sql
INSERT INTO user_preferences (user_id, theme) VALUES (1, 'blue');
-- ERROR: duplicate key value violates unique constraint
```

This also fails, because user `99` does not exist:

```sql
INSERT INTO user_preferences (user_id) VALUES (99);
-- ERROR: insert or update on table "user_preferences" violates
--        foreign key constraint
```

> **💡 Tip:** In this design, `user_preferences.id` is not needed. `user_id`
> alone could be the primary key, because it is already `UNIQUE NOT NULL`.
> The file adds `id` to keep every table looking the same — that is a style
> choice, not a rule.

### Extra `UNIQUE` note

`stream_users.email` has its own `UNIQUE`. That is a different job: it stops
two users with the same email. Do not confuse it with the foreign-key `UNIQUE`
on `user_preferences.user_id`.

---

## 6. Part 2 — One-to-Many

### The idea

One **director** makes **many movies**. Each movie has exactly **one**
director. This is the most common relationship in real databases.

```
directors                          director_movies
┌────┬──────────────────┐          ┌──────────┬──────────────┬─────────────┐
│ id │ name             │          │ movie_id │ title        │ director_id │
├────┼──────────────────┤          ├──────────┼──────────────┼─────────────┤
│ 1  │ Christopher Nolan│◄─────────┤ 1        │ Inception    │ 1           │
│    │                  │◄─────────┤ 2        │ Interstellar │ 1           │
│    │                  │◄─────────┤ 3        │ Dunkirk      │ 1           │
│ 2  │ Greta Gerwig     │◄─────────┤ 4        │ Lady Bird    │ 2           │
└────┴──────────────────┘          └──────────┴──────────────┴─────────────┘
```

Director `1` appears three times in the child table. That repetition is
allowed — and expected.

### Diagram

```mermaid
erDiagram
    directors ||--o{ director_movies : "directs many"
    directors {
        SERIAL id PK
        VARCHAR name
        INTEGER birth_year
        VARCHAR nationality
    }
    director_movies {
        SERIAL movie_id PK
        VARCHAR title
        INTEGER director_id FK "not UNIQUE"
        INTEGER release_year
        DECIMAL budget
    }
```

`||--o{` means: one director has **zero or many** movies. A new director with
no movies yet is still valid.

### Create the tables

```sql
CREATE TABLE directors (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  birth_year INTEGER,
  nationality VARCHAR(50)
);

CREATE TABLE director_movies (
  movie_id SERIAL PRIMARY KEY,
  title VARCHAR(200) NOT NULL,
  director_id INTEGER NOT NULL, -- No UNIQUE here, allows multiple movies per director
  release_year INTEGER,
  budget DECIMAL(12, 2),
  FOREIGN KEY (director_id) REFERENCES directors(id) ON DELETE RESTRICT
);
```

### The difference from Part 1

| Point          | One-to-one             | One-to-many           |
| -------------- | ---------------------- | --------------------- |
| `UNIQUE` on FK | Yes                    | **No**                |
| Child rows     | At most one per parent | Any number per parent |
| Family example | person ↔ passport      | parent → children     |
| Day 4 example  | user → preferences     | director → movies     |

### Insert data

```sql
INSERT INTO directors (name, birth_year, nationality) VALUES
('Christopher Nolan', 1970, 'British-American'),
('Greta Gerwig', 1983, 'American'),
('Denis Villeneuve', 1967, 'Canadian');

INSERT INTO director_movies (title, director_id, release_year, budget) VALUES
('Inception', 1, 2010, 160000000),
('Interstellar', 1, 2014, 165000000),
('Dunkirk', 1, 2017, 100000000),
('Lady Bird', 2, 2017, 10000000),
('Little Women', 2, 2019, 40000000),
('Arrival', 3, 2016, 47000000),
('Blade Runner 2049', 3, 2017, 150000000);
```

3 directors, 7 movies. Director `1` has 3 movies, director `2` has 2, and
director `3` has 2.

### Read the data

```sql
SELECT * FROM directors;
SELECT * FROM director_movies;
```

### Count children per parent

```sql
SELECT director_id, COUNT(*) AS movie_count
FROM director_movies
GROUP BY director_id;
```

| director_id | movie_count |
| ----------- | ----------- |
| 1           | 3           |
| 2           | 2           |
| 3           | 2           |

`GROUP BY director_id` makes one group for each director. `COUNT(*)` counts the
movies in each group.

> **⚠️ Note:** This result shows **IDs**, not names. Section 8 adds a `JOIN`
> to show the names. Also, a director with **no** movies does not appear at all,
> because there are no child rows to group. A `LEFT JOIN` fixes that.

### The "many" side decides

The foreign key lives in the **child** table (`director_movies`). This is an
important design rule:

- Put the foreign key in the table that can hold **many** rows.
- If you put `movie_id` inside `directors`, a director could have only one
  movie. Wrong.

---

## 7. Part 3 — Many-to-Many

### The idea

- One **actor** acts in **many films**.
- One **film** has **many actors**.

Neither table can hold a single foreign key for this. If `films` had an
`actor_id`, a film has only one actor. If `actors` had a `film_id`, an actor has
only one film.

The fix is a third table in the middle: a **junction table**. In `day-4.sql` it
is called `film_cast`.

```
actors                  film_cast                      films
┌──────────┬────────┐   ┌─────────┬─────────┬────────┐  ┌─────────┬───────────┐
│ actor_id │ name   │   │ cast_id │ film_id │actor_id│  │ film_id │ title     │
├──────────┼────────┤   ├─────────┼─────────┼────────┤  ├─────────┼───────────┤
│ 1        │ DiCaprio│◄──┤ 1       │ 1       │ 1      ├─►│ 1       │ Inception │
│ 2        │ Cotillard│◄─┤ 2       │ 1       │ 2      ├─►│         │           │
│ 3        │ Hardy  │◄───┤ 3       │ 1       │ 3      ├─►│         │           │
│ 3        │ Hardy  │◄───┤ 5       │ 2       │ 3      ├─►│ 2       │ TDKR      │
│ 4        │ Hathaway│◄──┤ 6       │ 3       │ 4      ├─►│ 3       │ Interst.  │
└──────────┴────────┘   └─────────┴─────────┴────────┘  └─────────┴───────────┘
```

`film_cast` links one film to one actor **per row**. Many rows = many-to-many.

### Diagram

```mermaid
erDiagram
    actors ||--o{ film_cast : "acts in"
    films ||--o{ film_cast : "has cast"
    actors {
        SERIAL actor_id PK
        VARCHAR name
        INTEGER birth_year
        VARCHAR country
    }
    films {
        SERIAL film_id PK
        VARCHAR title
        INTEGER release_year
        VARCHAR genre
    }
    film_cast {
        SERIAL cast_id PK
        INTEGER film_id FK
        INTEGER actor_id FK
        VARCHAR character_name
        VARCHAR role_type "default supporting"
    }
```

Read the middle table as **two** one-to-many links:

- `actors ||--o{ film_cast` — one actor has many cast rows.
- `films ||--o{ film_cast` — one film has many cast rows.

Many-to-many is just two one-to-many links that share a table.

### Create the tables

```sql
CREATE TABLE actors (
  actor_id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  birth_year INTEGER,
  country VARCHAR(50)
);

CREATE TABLE films (
  film_id SERIAL PRIMARY KEY,
  title VARCHAR(200) NOT NULL,
  release_year INTEGER,
  genre VARCHAR(50)
);

CREATE TABLE film_cast (
  cast_id SERIAL PRIMARY KEY,
  film_id INTEGER NOT NULL,
  actor_id INTEGER NOT NULL,
  character_name VARCHAR(100),
  role_type VARCHAR(20) DEFAULT 'supporting',
  FOREIGN KEY (film_id) REFERENCES films(film_id) ON DELETE CASCADE,
  FOREIGN KEY (actor_id) REFERENCES actors(actor_id) ON DELETE CASCADE,
  UNIQUE(film_id, actor_id)  -- Prevents same actor being cast twice in same film
);
```

### The `UNIQUE(film_id, actor_id)` rule

This is a **composite** unique rule: the pair of values must be unique. It does
**not** say `film_id` is unique alone, and it does **not** say `actor_id` is
unique alone.

| Pair (`film_id`, `actor_id`) | Allowed?                     |
| ---------------------------- | ---------------------------- |
| (1, 1)                       | Yes                          |
| (1, 2)                       | Yes — same film, other actor |
| (2, 1)                       | Yes — same actor, other film |
| (1, 1) a second time         | **No** — duplicate pair      |

Without this rule, the same actor could be added to the same film twice by
mistake, and every count would be wrong.

### The extra columns

`character_name` and `role_type` belong to the **relationship**, not to the
actor and not to the film. Leonardo DiCaprio is an actor. Dom Cobb is a
character in _Inception_. The junction table is the only place that fact
belongs.

> **💡 Tip:** This is a big plus of junction tables. They can hold data about
> the link itself: the character name, the role type, the date the actor
> joined, the salary. A plain foreign key cannot do this.

### Insert data

```sql
INSERT INTO actors (name, birth_year, country) VALUES
('Leonardo DiCaprio', 1974, 'USA'),
('Marion Cotillard', 1975, 'France'),
('Tom Hardy', 1977, 'UK'),
('Anne Hathaway', 1982, 'USA'),
('Matthew McConaughey', 1969, 'USA');

INSERT INTO films (title, release_year, genre) VALUES
('Inception', 2010, 'Sci-Fi'),
('The Dark Knight Rises', 2012, 'Action'),
('Interstellar', 2014, 'Sci-Fi'),
('Dunkirk', 2017, 'War');

INSERT INTO film_cast (film_id, actor_id, character_name, role_type) VALUES
-- Inception has 3 actors
(1, 1, 'Dom Cobb', 'lead'),
(1, 2, 'Mal Cobb', 'supporting'),
(1, 3, 'Eames', 'supporting'),
-- The Dark Knight Rises has 2 actors
(2, 3, 'Bane', 'lead'),
(2, 4, 'Catwoman', 'lead'),
-- Interstellar has 2 actors
(3, 4, 'Brand', 'supporting'),
(3, 5, 'Cooper', 'lead'),
-- Dunkirk has 1 actor
(4, 3, 'Farrier', 'supporting');
```

8 cast rows link 5 actors to 4 films.

### Read the data

```sql
SELECT * FROM actors;
SELECT * FROM films;
SELECT * FROM film_cast;
```

### Count on each side

```sql
-- How many films each actor has
SELECT actor_id, COUNT(*) AS film_count
FROM film_cast
GROUP BY actor_id
ORDER BY film_count DESC;

-- How many actors each film has
SELECT film_id, COUNT(*) AS actor_count
FROM film_cast
GROUP BY film_id
ORDER BY actor_count DESC;
```

**Films per actor:**

| actor_id | film_count |
| -------- | ---------- |
| 3        | 3          |
| 4        | 2          |
| 1        | 1          |
| 2        | 1          |
| 5        | 1          |

**Actors per film:**

| film_id | actor_count |
| ------- | ----------- |
| 1       | 3           |
| 2       | 2           |
| 3       | 2           |
| 4       | 1           |

### Count with names

The counts above show IDs. To show names, join the tables:

```sql
SELECT a.name, COUNT(*) AS film_count
FROM actors a
JOIN film_cast fc ON fc.actor_id = a.actor_id
GROUP BY a.name
ORDER BY film_count DESC;
```

| name                | film_count |
| ------------------- | ---------- |
| Tom Hardy           | 3          |
| Anne Hathaway       | 2          |
| Leonardo DiCaprio   | 1          |
| Marion Cotillard    | 1          |
| Matthew McConaughey | 1          |

### Test the rule

This fails, because Tom Hardy is already cast in film `1`:

```sql
INSERT INTO film_cast (film_id, actor_id) VALUES (1, 3);
-- ERROR: duplicate key value violates unique constraint
```

This also fails, because actor `99` does not exist:

```sql
INSERT INTO film_cast (film_id, actor_id) VALUES (1, 99);
-- ERROR: violates foreign key constraint
```

---

## 8. Combining Tables with `JOIN`

A foreign key **stores** the link. A `JOIN` **reads** across the link. Without
a join, you only see ID numbers.

### One-to-one: user with preferences

```sql
SELECT u.username, u.email, p.theme, p.autoplay, p.subtitle_language
FROM stream_users u
JOIN user_preferences p ON p.user_id = u.id;
```

| username          | email          | theme | autoplay | subtitle_language |
| ----------------- | -------------- | ----- | -------- | ----------------- |
| cinephile_jane    | jane@email.com | dark  | t        | English           |
| binge_watcher_bob | bob@email.com  | light | f        | English           |

### One-to-many: each movie with its director name

```sql
SELECT m.title, m.release_year, d.name AS director
FROM director_movies m
JOIN directors d ON d.id = m.director_id
ORDER BY d.name, m.release_year;
```

| title             | release_year | director          |
| ----------------- | ------------ | ----------------- |
| Inception         | 2010         | Christopher Nolan |
| Interstellar      | 2014         | Christopher Nolan |
| Dunkirk           | 2017         | Christopher Nolan |
| Arrival           | 2016         | Denis Villeneuve  |
| Blade Runner 2049 | 2017         | Denis Villeneuve  |
| Lady Bird         | 2017         | Greta Gerwig      |
| Little Women      | 2019         | Greta Gerwig      |

### One-to-many: count with the director name

```sql
SELECT d.name, COUNT(m.movie_id) AS movie_count
FROM directors d
LEFT JOIN director_movies m ON m.director_id = d.id
GROUP BY d.name
ORDER BY movie_count DESC;
```

`LEFT JOIN` keeps every director, even one with zero movies. `COUNT(m.movie_id)`
returns `0` for that director because `m.movie_id` is `NULL`.

> **⚠️ Note:** Use `COUNT(m.movie_id)`, not `COUNT(*)`. With `LEFT JOIN`,
> `COUNT(*)` counts the empty parent row as `1`, so a director with no movies
> would show `1` instead of `0`.

### Many-to-many: film with all its actors

This needs **two** joins, because two links must be crossed:

```
films ──► film_cast ──► actors
```

```sql
SELECT f.title, a.name AS actor, fc.character_name, fc.role_type
FROM films f
JOIN film_cast fc ON fc.film_id = f.film_id
JOIN actors a ON a.actor_id = fc.actor_id
ORDER BY f.title, a.name;
```

| title                 | actor               | character_name | role_type  |
| --------------------- | ------------------- | -------------- | ---------- |
| Dunkirk               | Tom Hardy           | Farrier        | supporting |
| Inception             | Leonardo DiCaprio   | Dom Cobb       | lead       |
| Inception             | Marion Cotillard    | Mal Cobb       | supporting |
| Inception             | Tom Hardy           | Eames          | supporting |
| Interstellar          | Anne Hathaway       | Brand          | supporting |
| Interstellar          | Matthew McConaughey | Cooper         | lead       |
| The Dark Knight Rises | Anne Hathaway       | Catwoman       | lead       |
| The Dark Knight Rises | Tom Hardy           | Bane           | lead       |

### Many-to-many: union of actors on one film

```sql
SELECT f.title,
       STRING_AGG(a.name, ', ' ORDER BY a.name) AS cast
FROM films f
JOIN film_cast fc ON fc.film_id = f.film_id
JOIN actors a ON a.actor_id = fc.actor_id
GROUP BY f.title
ORDER BY f.title;
```

| title                 | cast                                           |
| --------------------- | ---------------------------------------------- |
| Dunkirk               | Tom Hardy                                      |
| Inception             | Leonardo DiCaprio, Marion Cotillard, Tom Hardy |
| Interstellar          | Anne Hathaway, Matthew McConaughey             |
| The Dark Knight Rises | Anne Hathaway, Tom Hardy                       |

> **⚠️ Caveat:** `STRING_AGG ... GROUP BY f.title` groups films with the same
> title together. Use `GROUP BY f.film_id, f.title` if two films may share a
> title.

### Find films for one actor

```sql
SELECT f.title, f.release_year
FROM films f
JOIN film_cast fc ON fc.film_id = f.film_id
JOIN actors a ON a.actor_id = fc.actor_id
WHERE a.name = 'Tom Hardy';
```

| title                 | release_year |
| --------------------- | ------------ |
| Inception             | 2010         |
| The Dark Knight Rises | 2012         |
| Dunkirk               | 2017         |

### Find actors in two specific films

```sql
SELECT a.name
FROM actors a
JOIN film_cast fc ON fc.actor_id = a.actor_id
JOIN films f ON f.film_id = fc.film_id
WHERE f.title IN ('Inception', 'Interstellar')
GROUP BY a.name
HAVING COUNT(DISTINCT f.film_id) = 2;
```

This returns **no rows**. No actor is in both films: _Inception_ has DiCaprio,
Cotillard and Hardy; _Interstellar_ has Hathaway and McConaughey. An empty
result is the correct answer here — always check the data, do not assume the
query is wrong when it returns nothing.

### Join types in one table

| Join             | Keeps                                        | Use when                               |
| ---------------- | -------------------------------------------- | -------------------------------------- |
| `JOIN` (`INNER`) | Only rows that match on both sides           | You need complete links only           |
| `LEFT JOIN`      | All rows from the left table, matched or not | You must keep parents with no children |
| `RIGHT JOIN`     | All rows from the right table                | Rare; swap the tables instead          |
| `FULL JOIN`      | All rows from both sides                     | You need orphans on both sides         |

---

## 9. `ON DELETE`: `CASCADE`, `RESTRICT`, `SET NULL`

A foreign key controls what happens when someone deletes a **parent** row.
`day-4.sql` uses two different rules on purpose.

### `CASCADE` — delete the children too

```sql
FOREIGN KEY(user_id) REFERENCES stream_users(id) ON DELETE CASCADE
FOREIGN KEY (film_id) REFERENCES films(film_id) ON DELETE CASCADE
FOREIGN KEY (actor_id) REFERENCES actors(actor_id) ON DELETE CASCADE
```

```mermaid
flowchart LR
    A["DELETE stream_users WHERE id = 1"] --> B["PostgreSQL finds user_preferences WHERE user_id = 1"]
    B --> C["Deletes that preferences row too"]
    C --> D["No orphan rows left"]
```

- Good for data that has no meaning alone: preferences, cast entries.
- A preferences row without a user is useless.
- A cast row without a film is useless.

### `RESTRICT` — refuse the delete

```sql
FOREIGN KEY (director_id) REFERENCES directors(id) ON DELETE RESTRICT
```

```mermaid
flowchart LR
    A["DELETE directors WHERE id = 1"] --> B{"Any director_movies with director_id = 1?"}
    B -->|Yes| C["ERROR: update or delete violates foreign key constraint"]
    B -->|No| D["Delete succeeds"]
```

- Good for data you must not lose by accident: a director with movies.
- To delete such a director, first move or delete the movies.

### `SET NULL` and `SET DEFAULT` — keep the child, clear the link

Not used in `day-4.sql`, but worth knowing:

```sql
FOREIGN KEY (director_id) REFERENCES directors(id) ON DELETE SET NULL
```

The child row stays, and `director_id` becomes `NULL`. This needs the column to
allow `NULL`, so `NOT NULL` and `SET NULL` cannot be combined.

### Comparison

| Rule          | Parent delete                         | Child rows                    | Column must allow `NULL`? |
| ------------- | ------------------------------------- | ----------------------------- | ------------------------- |
| `CASCADE`     | Allowed                               | Deleted with the parent       | No                        |
| `RESTRICT`    | Blocked                               | Unchanged                     | No                        |
| `NO ACTION`   | Blocked (checked at end of statement) | Unchanged                     | No                        |
| `SET NULL`    | Allowed                               | Kept, link set to `NULL`      | **Yes**                   |
| `SET DEFAULT` | Allowed                               | Kept, link set to the default | No                        |

### Try it

```sql
-- Works: preferences for user 1 are removed too
DELETE FROM stream_users WHERE id = 1;

-- Fails: Nolan still directs three movies
DELETE FROM directors WHERE id = 1;

-- Works after the movies are gone
DELETE FROM director_movies WHERE director_id = 1;
DELETE FROM directors WHERE id = 1;
```

> **⚠️ Warning:** `CASCADE` deletes rows you did not name. Check the rule
> before you run a `DELETE` on a parent table.

---

## 10. How to Choose a Relationship

Use this flow when you design two tables:

```mermaid
flowchart TD
    A["Two things: A and B"] --> B{"Can one A link to many B?"}
    B -->|No| C{"Can one B link to many A?"}
    B -->|Yes| D{"Can one B link to many A?"}
    C -->|No| E["One-to-one: UNIQUE foreign key"]
    C -->|Yes| F["One-to-many: foreign key in B"]
    D -->|No| G["One-to-many: foreign key in B"]
    D -->|Yes| H["Many-to-many: junction table"]
```

### Short table

| Question                                     | Answer | Design                       |
| -------------------------------------------- | ------ | ---------------------------- |
| One A ↔ one B only?                          | Yes    | FK with `UNIQUE`             |
| One A → many B, one B → one A?               | Yes    | Plain FK in B                |
| One A → many B, one B → many A?              | Yes    | Junction table               |
| Link needs its own data (role, date, price)? | Yes    | Junction table, not plain FK |

### Practical rules

1. **The foreign key goes in the child table.** The "many" side holds the link.
2. **Add `UNIQUE` only for one-to-one.** Never by accident.
3. **A junction table has two foreign keys** and usually a composite `UNIQUE`.
4. **Pick the delete rule on purpose.** `CASCADE` for dependent data,
   `RESTRICT` for important data.
5. **Do not store the same fact twice.** If `film_cast` holds the character,
   `actors` must not.
6. **Give the child column `NOT NULL`** when a child must always have a parent.

---

## 11. Full Walkthrough

`day-4.sql` in the order it runs:

```
┌─────────────────────────────────────┐
│ stream_users + user_preferences     │  ONE-TO-ONE
│ UNIQUE foreign key + CASCADE        │
└──────────────────┬──────────────────┘
                   ▼
┌─────────────────────────────────────┐
│ directors + director_movies         │  ONE-TO-MANY
│ plain foreign key + RESTRICT        │
└──────────────────┬──────────────────┘
                   ▼
┌─────────────────────────────────────┐
│ actors + films + film_cast          │  MANY-TO-MANY
│ junction table + composite UNIQUE   │
└──────────────────┬──────────────────┘
                   ▼
            3 relationships complete
```

### Object summary

| Table              | Primary key | Foreign key(s)                                              | Special rule                |
| ------------------ | ----------- | ----------------------------------------------------------- | --------------------------- |
| `stream_users`     | `id`        | —                                                           | `email` `UNIQUE`            |
| `user_preferences` | `id`        | `user_id` → `stream_users.id`                               | `user_id` `UNIQUE`          |
| `directors`        | `id`        | —                                                           | —                           |
| `director_movies`  | `movie_id`  | `director_id` → `directors.id`                              | `ON DELETE RESTRICT`        |
| `actors`           | `actor_id`  | —                                                           | —                           |
| `films`            | `film_id`   | —                                                           | —                           |
| `film_cast`        | `cast_id`   | `film_id` → `films.film_id`, `actor_id` → `actors.actor_id` | `UNIQUE(film_id, actor_id)` |

### Row counts after the inserts

| Table              | Rows |
| ------------------ | ---- |
| `stream_users`     | 2    |
| `user_preferences` | 2    |
| `directors`        | 3    |
| `director_movies`  | 7    |
| `actors`           | 5    |
| `films`            | 4    |
| `film_cast`        | 8    |

### Check the structure

```sql
\d stream_users
\d user_preferences
\d director_movies
\d film_cast
```

`psql` shows `UNIQUE` and `FOREIGN KEY` rules under "Indexes" and
"Foreign-key constraints".

---

## 12. Common Mistakes

| Mistake                                        | Result                              | Fix                                      |
| ---------------------------------------------- | ----------------------------------- | ---------------------------------------- |
| Foreign key without `UNIQUE` for one-to-one    | Becomes one-to-many by accident     | Add `UNIQUE` to the link column          |
| `UNIQUE` added to a one-to-many link column    | Each parent can have only one child | Remove `UNIQUE`                          |
| Foreign key inside the parent table            | Parent gets only one child          | Move the FK to the child table           |
| Many-to-many with one FK only                  | One side limited to one row         | Use a junction table                     |
| No composite `UNIQUE` on the junction table    | Duplicate links, wrong counts       | Add `UNIQUE(film_id, actor_id)`          |
| Counting with the wrong `ON DELETE`            | Counts drop after a delete          | Check the rule; use `RESTRICT` if needed |
| `COUNT(*)` with `LEFT JOIN`                    | Empty parents counted as 1          | Use `COUNT(child.id)`                    |
| `INNER JOIN` when parents may have no children | Rows missing from the result        | Use `LEFT JOIN`                          |
| Insert child row before parent row             | Foreign key error                   | Insert parents first                     |
| Relying on `SERIAL` starting at `1`            | Wrong IDs after a failed insert     | Query the IDs, or use `RETURNING id`     |
| `ON DELETE SET NULL` on a `NOT NULL` column    | Rule rejected or delete fails       | Drop `NOT NULL`, or use another rule     |
| Running the script twice                       | "already exists" errors             | Use a fresh database                     |

---

## 13. Practice Exercises

Try these on the tables from `day-4.sql`.

1. **Spot the type.** Which relationship is `actors` ↔ `films`? Which table
   holds the foreign keys?
2. **One-to-one rule.** What single change makes `user_preferences` a
   one-to-many table?
3. **Count the many side.** Write a query that lists each director name with
   their number of movies, including directors with zero movies.
4. **Junction insert.** Try to add `Leonardo DiCaprio` (actor `1`) to
   _Interstellar_ (film `3`). Does `UNIQUE(film_id, actor_id)` block it? Explain
   what that rule really stops.
5. **Many-to-many read.** List every actor in `The Dark Knight Rises`.
6. **Role filter.** List every `lead` role with the film title and actor name.
7. **Delete rule.** What happens to `film_cast` rows if you delete the film
   `Dunkirk`? What happens if you delete director `1`?
8. **New relationship.** Design a one-to-many link between `films` and
   `reviews` (one review per viewer per film). Write the `CREATE TABLE`.
9. **Two-sided count.** Write one query that shows each film title with its
   number of actors.
10. **Orphan check.** Write a query that finds any `film_cast` row with no
    matching film. (It should return nothing.)

---

## 14. Answers

### 1. Spot the type

Many-to-many. The foreign keys `film_id` and `actor_id` are both in the junction
table `film_cast`.

### 2. One-to-one rule

Remove `UNIQUE` from `user_preferences.user_id`:

```sql
ALTER TABLE user_preferences
DROP CONSTRAINT user_preferences_user_id_key;
```

The constraint name may differ. Check it with `\d user_preferences`.

### 3. Count the many side

```sql
SELECT d.name, COUNT(m.movie_id) AS movie_count
FROM directors d
LEFT JOIN director_movies m ON m.director_id = d.id
GROUP BY d.name
ORDER BY movie_count DESC;
```

### 4. Junction insert

The insert **succeeds**. `UNIQUE(film_id, actor_id)` only blocks a repeated
**pair**. The pair `(3, 5)` already exists (Matthew McConaughey as Cooper), but
`(3, 1)` is new, so it is allowed:

```sql
INSERT INTO film_cast (film_id, actor_id, character_name, role_type)
VALUES (3, 1, 'Cooper', 'lead');
```

This now puts **two** actors in the same character role. The composite key does
not stop that. If a rule like that is needed, add it yourself, for example
`UNIQUE(film_id, character_name)`.

### 5. Many-to-many read

```sql
SELECT a.name, fc.character_name
FROM films f
JOIN film_cast fc ON fc.film_id = f.film_id
JOIN actors a ON a.actor_id = fc.actor_id
WHERE f.title = 'The Dark Knight Rises';
```

Result: Tom Hardy (Bane), Anne Hathaway (Catwoman).

### 6. Role filter

```sql
SELECT f.title, a.name, fc.character_name
FROM film_cast fc
JOIN films f ON f.film_id = fc.film_id
JOIN actors a ON a.actor_id = fc.actor_id
WHERE fc.role_type = 'lead'
ORDER BY f.title;
```

### 7. Delete rule

- `film_cast.film_id` is `ON DELETE CASCADE`, so deleting `Dunkirk` deletes its
  one cast row.
- `director_movies.director_id` is `ON DELETE RESTRICT`, so deleting director
  `1` **fails** while that director still has movies.

### 8. New relationship

```sql
CREATE TABLE reviews (
  review_id SERIAL PRIMARY KEY,
  film_id INTEGER NOT NULL,
  viewer_id INTEGER NOT NULL,
  rating INTEGER CHECK (rating BETWEEN 1 AND 5),
  review_text TEXT,
  reviewed_on DATE DEFAULT CURRENT_DATE,
  FOREIGN KEY (film_id) REFERENCES films(film_id) ON DELETE CASCADE,
  UNIQUE (film_id, viewer_id)
);
```

One film has many reviews. Each viewer writes at most one review per film, so
the pair is unique.

### 9. Two-sided count

```sql
SELECT f.title, COUNT(fc.actor_id) AS actor_count
FROM films f
LEFT JOIN film_cast fc ON fc.film_id = f.film_id
GROUP BY f.film_id, f.title
ORDER BY actor_count DESC;
```

### 10. Orphan check

```sql
SELECT fc.*
FROM film_cast fc
LEFT JOIN films f ON f.film_id = fc.film_id
WHERE f.film_id IS NULL;
```

Returns no rows. The foreign key already stops orphans — this query is a way to
prove it.

---

## 15. Quick Summary

- A **relationship** links two tables through a **foreign key**.
- **One-to-one:** foreign key with `UNIQUE`. One parent, at most one child.
- **One-to-many:** plain foreign key in the **child** table. No `UNIQUE`.
- **Many-to-many:** a **junction table** with two foreign keys and a composite
  `UNIQUE`.
- The foreign key always lives in the table that can hold **many** rows.
- A junction table can also store data about the link: character name, role,
  date, price.
- Read across the link with `JOIN`. Two links need two joins.
- `LEFT JOIN` keeps parents with no children. Use `COUNT(child.id)` with it.
- `ON DELETE CASCADE` deletes children with the parent. `RESTRICT` blocks the
  delete. `SET NULL` clears the link but keeps the child.
- `SERIAL` gives the IDs. Do not hard-code `1, 2, 3` unless you created a fresh
  database.

> **Next:** Day 5 builds on these links with `JOIN` practice and aggregate
> queries. Until then, practise: design a schema for a music app (artists,
> albums, songs, playlists) and label each relationship as one-to-one,
> one-to-many, or many-to-many.
