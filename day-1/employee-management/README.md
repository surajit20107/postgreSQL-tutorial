<div align="center">

# 👔 Employee Management API

**A beginner-friendly REST API with Node.js, Express, and PostgreSQL**

![Node](https://img.shields.io/badge/Node.js-18%2B-339933?style=for-the-badge&logo=node.js&logoColor=white)
![Express](https://img.shields.io/badge/Express-5-000000?style=for-the-badge&logo=express&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169e1?style=for-the-badge&logo=postgresql&logoColor=white)
![Level](https://img.shields.io/badge/Level-Beginner-2ea44f?style=for-the-badge)

</div>

---

## 📑 Table of Contents

1. [What This Project Teaches](#1-what-this-project-teaches)
2. [Features](#2-features)
3. [Tech Stack](#3-tech-stack)
4. [Project Structure](#4-project-structure)
5. [How It Works](#5-how-it-works)
6. [Getting Started](#6-getting-started)
7. [Understanding the SQL](#7-understanding-the-sql)
8. [API Reference](#8-api-reference)
9. [Quick Test with curl](#9-quick-test-with-curl)
10. [Common Issues](#10-common-issues)
11. [Notes and Best Practices](#11-notes-and-best-practices)
12. [Learning Path](#12-learning-path)

---

## 1. What This Project Teaches

SQL Day 1 taught you `CREATE TABLE`, `INSERT`, `SELECT`, `UPDATE`, and `DELETE` in a database shell. This project shows the same SQL working inside a real web server.

By reading and running this project you will learn:

- ✅ How to create a table with rules (`PRIMARY KEY`, `NOT NULL`, `UNIQUE`, `CHECK`)
- ✅ How to load sample data from a SQL file
- ✅ How to connect Express to PostgreSQL with the `pg` library
- ✅ How to run SQL from a Node.js route
- ✅ How to pass user input safely with `$1`, `$2` placeholders
- ✅ How to return good HTTP status codes: `200`, `400`, `404`, `409`, `500`
- ✅ How to test an API with `curl`

---

## 2. Features

| Feature          | Description                                               |
| ---------------- | --------------------------------------------------------- |
| CRUD endpoints   | Create, list, get, update, and delete employees           |
| Input validation | Checks required fields and numeric ids                    |
| Safe SQL         | Uses parameterized queries, not string concatenation      |
| Partial updates  | `PUT` changes only the fields you send                    |
| Unique email     | Rejects a duplicate email with `409 Conflict`             |
| Auto timestamps  | `created_at` and `updated_at` are set by the database     |
| Health checks    | `/healthz` for the server, `/db-healthz` for the database |

---

## 3. Tech Stack

| Tool          | Purpose                                          |
| ------------- | ------------------------------------------------ |
| Node.js       | JavaScript runtime                               |
| Express 5     | Web server and routing                           |
| PostgreSQL    | Database                                         |
| `pg`          | PostgreSQL client for Node.js                    |
| `dotenv`      | Loads settings from `.env`                       |
| `npm run dev` | Runs Node in `--watch` mode (restarts on change) |

---

## 4. Project Structure

```
employee-management/
├── migrations/
│   └── employee.sql     # Creates the employees table
├── seed/
│   └── seed.sql         # Inserts 10 sample employees
├── src/
│   └── index.js         # Express server and all API routes
├── .env.sample          # Example environment variables
├── package.json
└── README.md
```

| Path                      | What it is                                                      |
| ------------------------- | --------------------------------------------------------------- |
| `migrations/employee.sql` | The **structure** of the database (like Day 1's `CREATE TABLE`) |
| `seed/seed.sql`           | The **starting data** (like Day 1's `INSERT`)                   |
| `src/index.js`            | The **API** that reads and writes that table                    |
| `.env`                    | Your private settings (not shared)                              |

---

## 5. How It Works

### Request flow

```
 Client (curl / Postman / browser)
        │  HTTP request: GET /api/employees
        ▼
 ┌──────────────────────────┐
 │  Express (src/index.js)  │
 │  finds the matching route│
 └────────────┬─────────────┘
              │  pool.query("SELECT * FROM employees")
              ▼
 ┌──────────────────────────┐
 │       PostgreSQL         │
 │   employees table        │
 └────────────┬─────────────┘
              │  rows
              ▼
 ┌──────────────────────────┐
 │  res.json({ success:true,│
 │             data: rows })│
 └──────────────────────────┘
              ▼
 Client receives JSON
```

### How the database connection works

```js
const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});
```

- `Pool` keeps a small set of connections open and reuses them.
- `DATABASE_URL` comes from the `.env` file.
- `pool.query(sql, values)` sends one query and returns a result object.
- `result.rows` is an array of rows. `result.rowCount` is the number of rows affected.

### Why `$1`, `$2` placeholders matter

```js
pool.query(`SELECT * FROM employees WHERE emp_id = $1`, [id]);
```

`$1` is a placeholder. The database receives the SQL text and the value `id` **separately**. The value can never be treated as SQL code. This protects the database from **SQL injection**, where user input tries to change your query.

---

## 6. Getting Started

### Prerequisites

- Node.js 18 or newer
- PostgreSQL (local or hosted)
- `npm` (comes with Node.js)

### Step 1 — Install dependencies

```bash
cd employee-management
npm install
```

### Step 2 — Create the database

```bash
createdb company_db
```

Or inside `psql`:

```sql
CREATE DATABASE company_db;
```

### Step 3 — Set environment variables

Copy the sample file, then edit the values:

```bash
cp .env.sample .env
```

```env
DATABASE_URL="postgresql://username:password@localhost:5432/company_db"
PORT=3000
```

| Variable       | Description                  | Default  |
| -------------- | ---------------------------- | -------- |
| `DATABASE_URL` | PostgreSQL connection string | required |
| `PORT`         | Port the server listens on   | `3000`   |

### Step 4 — Create the table and add sample data

```bash
psql "$DATABASE_URL" -f migrations/employee.sql
psql "$DATABASE_URL" -f seed/seed.sql
```

- The first command creates the `employees` table.
- The second command inserts 10 employees.
- You can check the data:

```bash
psql "$DATABASE_URL" -c "SELECT emp_id, fname, dept, salary FROM employees;"
```

### Step 5 — Start the server

```bash
npm run dev
```

`npm run dev` starts `node --watch src/index.js`. The server restarts when a file changes.

When the connection works, the terminal shows:

```
✅ Database connected
```

If the connection fails, it shows:

```
❌ Error connecting database: ...
```

Check your `DATABASE_URL` and make sure PostgreSQL is running.

### Step 6 — Test the server

```bash
curl http://localhost:3000/healthz
```

```json
{
  "success": true,
  "message": "server up and running...!!"
}
```

---

## 7. Understanding the SQL

### The table: `migrations/employee.sql`

```sql
CREATE TABLE IF NOT EXISTS employees(
  emp_id SERIAL PRIMARY KEY,
  fname VARCHAR(50) NOT NULL,
  lname VARCHAR(50) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  dept VARCHAR(50) NOT NULL,
  salary NUMERIC(10, 2) CHECK (salary > 0),
  hire_date DATE NOT NULL DEFAULT CURRENT_DATE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

Line by line:

| Part                                           | What it does                                                                        |
| ---------------------------------------------- | ----------------------------------------------------------------------------------- |
| `CREATE TABLE IF NOT EXISTS employees`         | Creates the table only if it does not exist yet                                     |
| `emp_id SERIAL PRIMARY KEY`                    | `SERIAL` creates an auto-increment number. `PRIMARY KEY` makes it the unique row id |
| `VARCHAR(50) NOT NULL`                         | Text field that **must** have a value                                               |
| `email VARCHAR(100) UNIQUE NOT NULL`           | Email must be present and **cannot repeat** across rows                             |
| `salary NUMERIC(10, 2)`                        | A decimal number with 2 digits after the point                                      |
| `CHECK (salary > 0)`                           | The database rejects any salary of 0 or less                                        |
| `hire_date DATE NOT NULL DEFAULT CURRENT_DATE` | A date field. If left out, today's date is used                                     |
| `TIMESTAMP DEFAULT CURRENT_TIMESTAMP`          | A date and time. Defaults to now                                                    |

### The sample data: `seed/seed.sql`

```sql
INSERT INTO employees (fname, lname, email, dept, salary, hire_date)
VALUES
('Robert', 'Carter', 'robert.carter@company.com', 'Engineering', 88000.00, '2019-04-12'),
...
('Margaret', 'Reed', 'margaret.reed@company.com', 'Finance', 71000.00, '2022-10-11');
```

What this does:

- `emp_id`, `created_at`, and `updated_at` are **not** listed. The database fills them using `SERIAL` and `DEFAULT`.
- 10 rows are added in one query, using the multi-row `INSERT` from Day 1.
- If you run the seed twice, the second run fails on `UNIQUE` email. Clear the table first:

```sql
TRUNCATE employees RESTART IDENTITY;
```

`TRUNCATE` removes all rows. `RESTART IDENTITY` resets `emp_id` back to 1.

### The queries inside `src/index.js`

| Route                       | SQL                                                        | Day 1 idea         |
| --------------------------- | ---------------------------------------------------------- | ------------------ |
| `GET /api/employees`        | `SELECT * FROM employees`                                  | `SELECT`           |
| `GET /api/employees/:id`    | `SELECT * FROM employees WHERE emp_id = $1`                | `SELECT` + `WHERE` |
| `POST /api/employees`       | `INSERT INTO employees (...) VALUES (...) RETURNING ...`   | `INSERT`           |
| `PUT /api/employees/:id`    | `UPDATE employees SET ... WHERE emp_id = $N RETURNING ...` | `UPDATE` + `WHERE` |
| `DELETE /api/employees/:id` | `DELETE FROM employees WHERE emp_id = $1 RETURNING ...`    | `DELETE` + `WHERE` |

`RETURNING` is a PostgreSQL feature. It returns the changed row in the same query. This saves a second `SELECT`.

---

## 8. API Reference

**Base URL:** `http://localhost:3000`

All responses are JSON.

- Success: `"success": true`
- Failure: `"success": false` and an `error` message

### Status code guide

| Code  | Meaning in this API                        |
| ----- | ------------------------------------------ |
| `200` | Request worked                             |
| `400` | Bad input: missing field or non-numeric id |
| `404` | Employee not found                         |
| `409` | Email already exists                       |
| `500` | Server or database error                   |

### Health checks

#### `GET /healthz`

Checks that the server is running.

```json
{
  "success": true,
  "message": "server up and running...!!"
}
```

#### `GET /db-healthz`

Checks the database connection. Returns the current database time and name.

```json
{
  "success": true,
  "message": [
    {
      "now": "2026-12-21T10:00:00.000Z",
      "db": "company_db"
    }
  ]
}
```

---

### `GET /api/employees`

Returns all employees.

**Response `200`**

```json
{
  "success": true,
  "data": [
    {
      "emp_id": 1,
      "fname": "Robert",
      "lname": "Carter",
      "email": "robert.carter@company.com",
      "dept": "Engineering",
      "salary": "88000.00",
      "hire_date": "2019-04-12T00:00:00.000Z",
      "created_at": "...",
      "updated_at": "..."
    }
  ],
  "count": 10
}
```

---

### `GET /api/employees/:id`

Returns one employee by `emp_id`.

**Example:** `GET /api/employees/1`

**Response `200`**

```json
{
  "success": true,
  "data": {
    "emp_id": 1,
    "fname": "Robert",
    "lname": "Carter",
    "email": "robert.carter@company.com",
    "dept": "Engineering",
    "salary": "88000.00",
    "hire_date": "2019-04-12T00:00:00.000Z",
    "created_at": "...",
    "updated_at": "..."
  }
}
```

**Errors**

- `400` — `id` is not a number
- `404` — employee not found

---

### `POST /api/employees`

Creates a new employee.

**Request body**

| Field    | Type   | Required |
| -------- | ------ | -------- |
| `fname`  | string | yes      |
| `lname`  | string | yes      |
| `email`  | string | yes      |
| `dept`   | string | yes      |
| `salary` | number | yes      |

Example request:

```json
{
  "fname": "Alice",
  "lname": "Walker",
  "email": "alice.walker@company.com",
  "dept": "Engineering",
  "salary": 85000
}
```

**Response `200`**

```json
{
  "success": true,
  "data": [
    {
      "emp_id": 11,
      "fname": "Alice",
      "lname": "Walker"
    }
  ]
}
```

**Errors**

- `400` — one or more required fields are missing
- `500` — database error, for example a duplicate email

---

### `PUT /api/employees/:id`

Updates one or more fields of an existing employee. `updated_at` is set automatically.

**Request body (all fields optional)**

`fname`, `lname`, `email`, `dept`, `salary`, `hire_date`

Example request:

```json
{
  "dept": "Finance",
  "salary": 92000
}
```

**How it works**

1. The route checks that `id` is a number.
2. It collects only the fields you sent.
3. It builds the `SET` part of the SQL with `$1`, `$2`, ... in order.
4. It adds `updated_at = CURRENT_TIMESTAMP`.
5. It runs `UPDATE ... WHERE emp_id = $N RETURNING ...`.

**Response `200`** — the full updated employee row is in `data`.

**Errors**

- `400` — `id` is not a number, or no fields were provided
- `404` — employee not found
- `409` — email already used by another employee
- `500` — database error

---

### `DELETE /api/employees/:id`

Deletes an employee by `emp_id`.

**Response `200`**

```json
{
  "success": true,
  "message": "Deleted employee with id 11",
  "data": {
    "emp_id": 11,
    "fname": "Alice",
    "lname": "Walker",
    "email": "alice.walker@company.com"
  }
}
```

**Errors**

- `400` — `id` is not a number
- `404` — employee not found

---

## 9. Quick Test with curl

Copy and run these in order. This follows the same create → read → update → delete path as Day 1.

### 1. Server health

```bash
curl http://localhost:3000/healthz
```

### 2. List all employees

```bash
curl http://localhost:3000/api/employees
```

### 3. Get one employee

```bash
curl http://localhost:3000/api/employees/1
```

### 4. Create an employee

```bash
curl -X POST http://localhost:3000/api/employees \
  -H "Content-Type: application/json" \
  -d '{"fname":"Alice","lname":"Walker","email":"alice.walker@company.com","dept":"Engineering","salary":85000}'
```

### 5. Update an employee

```bash
curl -X PUT http://localhost:3000/api/employees/1 \
  -H "Content-Type: application/json" \
  -d '{"dept":"Finance","salary":92000}'
```

### 6. Test error cases

```bash
# Missing fields -> 400
curl -X POST http://localhost:3000/api/employees \
  -H "Content-Type: application/json" \
  -d '{"fname":"NoSalary"}'

# Bad id -> 400
curl http://localhost:3000/api/employees/abc

# Not found -> 404
curl http://localhost:3000/api/employees/99999

# Duplicate email -> 409 on update
curl -X PUT http://localhost:3000/api/employees/1 \
  -H "Content-Type: application/json" \
  -d '{"email":"robert.carter@company.com"}'
```

### 7. Delete the employee you created

```bash
curl -X DELETE http://localhost:3000/api/employees/11
```

---

## 10. Common Issues

| Symptom                               | Cause                                               | Fix                                                   |
| ------------------------------------- | --------------------------------------------------- | ----------------------------------------------------- |
| `Database connected` never prints     | Wrong `DATABASE_URL` or PostgreSQL is not running   | Check the connection string and start PostgreSQL      |
| `relation "employees" does not exist` | The migration was not run                           | Run `psql "$DATABASE_URL" -f migrations/employee.sql` |
| `409` on create or update             | The email already exists                            | Use a different email or update the existing record   |
| `500` on create with duplicate email  | The handler does not map `23505` to `409` on `POST` | Use another email                                     |
| Server does not start                 | Port already in use                                 | Set a different `PORT` in `.env`                      |
| Changes do not reload                 | Server not in watch mode                            | Use `npm run dev`                                     |
| Seed fails the second time            | `email` must be unique                              | Run `TRUNCATE employees RESTART IDENTITY;` first      |

---

## 11. Notes and Best Practices

- **Always use placeholders.** Write `$1`, `$2` instead of joining strings into SQL. This stops SQL injection.
- **Check `rowCount`.** A value of `0` means no row matched. Return `404` in that case.
- **Let the database protect the data.** `NOT NULL`, `UNIQUE`, and `CHECK` catch bad data even if the API misses it.
- **`RETURNING` saves a query.** Use it to get the row you just inserted, updated, or deleted.
- **`NUMERIC` comes back as a string.** The API returns salary as `"88000.00"`. This keeps exact decimal precision.
- **No pagination yet.** `GET /api/employees` returns every row. Add `LIMIT` and `OFFSET` for large tables.
- **Keep secrets out of Git.** `.env` holds your database password. Never commit it.

---

## 12. Learning Path

```
 day-1.sql                        employee-management
 ─────────                        ───────────────────
 CREATE TABLE  ───────────────►   migrations/employee.sql
 INSERT        ───────────────►   seed/seed.sql
 SELECT        ───────────────►   GET /api/employees
 SELECT + WHERE ──────────────►   GET /api/employees/:id
 UPDATE + WHERE ──────────────►   PUT /api/employees/:id
 DELETE + WHERE ──────────────►   DELETE /api/employees/:id
```

Next steps to practice:

1. Add a `GET /api/employees?dept=Engineering` filter with `WHERE dept = $1`.
2. Add `ORDER BY salary DESC` to the list endpoint.
3. Add `LIMIT` and `OFFSET` for pagination.
4. Add a `departments` table and use `INNER JOIN`.
5. Add tests with a tool like `node:test` or `supertest`.
