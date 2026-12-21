# Employee Management API

A small REST API to manage employee records. It is built with Node.js, Express, and PostgreSQL. It shows how to connect an Express server to a database and run create, read, update, and delete (CRUD) queries with parameterized SQL.

---

## Features

- Create, list, fetch, update, and delete employees
- Input validation for required fields and numeric ids
- Parameterized SQL queries (safe against SQL injection)
- Unique email constraint with a clear `409 Conflict` response
- Partial updates: send only the fields you want to change
- Automatic `created_at` and `updated_at` timestamps
- Server and database health check routes

---

## Tech Stack

| Tool       | Purpose                       |
| ---------- | ----------------------------- |
| Node.js    | JavaScript runtime            |
| Express 5  | Web server and routing        |
| PostgreSQL | Database                      |
| `pg`       | PostgreSQL client for Node.js |
| `dotenv`   | Loads settings from `.env`    |

---

## Project Structure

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

---

## Prerequisites

- Node.js 18 or newer
- PostgreSQL (running locally or a hosted instance)
- `npm` (comes with Node.js)

---

## Getting Started

### 1. Install dependencies

```bash
cd employee-management
npm install
```

### 2. Create the database

Create an empty database in PostgreSQL:

```bash
createdb company_db
```

Or run this inside the `psql` shell:

```sql
CREATE DATABASE company_db;
```

### 3. Set environment variables

Copy the sample file and fill in your values:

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

### 4. Create the table and add sample data

```bash
psql "$DATABASE_URL" -f migrations/employee.sql
psql "$DATABASE_URL" -f seed/seed.sql
```

The seed script adds 10 sample employees across Engineering, Finance, Sales, HR, Marketing, and Operations.

### 5. Start the server

```bash
npm run dev
```

`npm run dev` uses Node's `--watch` mode and restarts on file changes. You should see `Database connected` in the terminal.

---

## Database Schema

Table: `employees`

| Column       | Type             | Rules                                          |
| ------------ | ---------------- | ---------------------------------------------- |
| `emp_id`     | `SERIAL`         | Primary key, auto-increment                    |
| `fname`      | `VARCHAR(50)`    | Required                                       |
| `lname`      | `VARCHAR(50)`    | Required                                       |
| `email`      | `VARCHAR(100)`   | Required, unique                               |
| `dept`       | `VARCHAR(50)`    | Required                                       |
| `salary`     | `NUMERIC(10, 2)` | Must be greater than 0                         |
| `hire_date`  | `DATE`           | Required, defaults to today                    |
| `created_at` | `TIMESTAMP`      | Defaults to current time                       |
| `updated_at` | `TIMESTAMP`      | Defaults to current time, updated on each edit |

---

## API Reference

Base URL: `http://localhost:3000`

All responses are JSON. Successful responses include `"success": true`. Failed responses include `"success": false` and an `error` message.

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

Example:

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
- `500` — database error (for example, a duplicate email)

---

### `PUT /api/employees/:id`

Updates one or more fields of an existing employee. You can send only the fields you want to change. `updated_at` is set automatically.

**Request body (all fields optional)**

`fname`, `lname`, `email`, `dept`, `salary`, `hire_date`

Example:

```json
{
  "dept": "Finance",
  "salary": 92000
}
```

**Response `200`** — the full updated employee row in `data`.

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

## Quick Test with curl

```bash
# Server health
curl http://localhost:3000/healthz

# List all employees
curl http://localhost:3000/api/employees

# Get one employee
curl http://localhost:3000/api/employees/1

# Create an employee
curl -X POST http://localhost:3000/api/employees \
  -H "Content-Type: application/json" \
  -d '{"fname":"Alice","lname":"Walker","email":"alice.walker@company.com","dept":"Engineering","salary":85000}'

# Update an employee
curl -X PUT http://localhost:3000/api/employees/1 \
  -H "Content-Type: application/json" \
  -d '{"dept":"Finance","salary":92000}'

# Delete an employee
curl -X DELETE http://localhost:3000/api/employees/11
```

---

## Common Issues

| Symptom                               | Cause                                          | Fix                                                   |
| ------------------------------------- | ---------------------------------------------- | ----------------------------------------------------- |
| `Database connected` never prints     | Wrong `DATABASE_URL` or PostgreSQL not running | Check the connection string and start PostgreSQL      |
| `relation "employees" does not exist` | Migration was not run                          | Run `psql "$DATABASE_URL" -f migrations/employee.sql` |
| `409` on create or update             | Email already exists                           | Use a different email or update the existing record   |
| Server does not start                 | Port already in use                            | Set a different `PORT` in `.env`                      |
| Changes do not reload                 | Not using watch mode                           | Run `npm run dev`                                     |

---

## Notes

- The API uses `$1`, `$2`, ... placeholders. Values are sent separately from the query text, so user input cannot change the SQL.
- The server returns `salary` as a string (e.g. `"88000.00"`) because PostgreSQL `NUMERIC` values keep exact precision.
- The `GET /api/employees` route returns all rows with no pagination. Add `LIMIT` and `OFFSET` for large tables.
