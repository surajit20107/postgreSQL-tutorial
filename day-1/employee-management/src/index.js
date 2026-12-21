import express from "express";
import dotenv from "dotenv";
import { Pool } from "pg";

dotenv.config();

const app = express();

app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// create database pool
const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});

// connect database
pool.connect((err, client, release) => {
  if (err) {
    console.log("❌ Error connecting database:", err.stack);
  } else {
    console.log("✅ Database connected");
    release();
  }
});

// api health check route
app.get("/healthz", (_req, res) => {
  res.status(200).json({
    success: true,
    message: "server up and running...!!",
  });
});

// database health check route
app.get("/db-healthz", async (_req, res) => {
  try {
    const { rows } = await pool.query(
      `SELECT NOW() AS now, current_database() AS db`,
    );
    res.status(200).json({
      success: true,
      message: rows,
    });
  } catch (err) {
    console.error("db health check failed:", err.message);
    res.status(500).json({
      uccess: false,
      error: err.message,
    });
  }
});

// get all employees record from database
app.get("/api/employees", async (_req, res) => {
  try {
    const result = await pool.query(`SELECT * FROM employees`);
    res.status(200).json({
      success: true,
      data: result.rows,
      count: result.rowCount,
    });
  } catch (err) {
    console.error("error fetching employess:", err.message);
    res.status(500).json({
      success: false,
      error: err.error,
    });
  }
});

// Get single employee row by emp_id
app.get("/api/employees/:id", async (req, res) => {
  const { id } = req.params;

  // Validate id is a number
  if (!Number.isInteger(Number(id))) {
    return res.status(400).json({
      success: false,
      error: "Invalid employee id",
    });
  }

  const query = `SELECT * FROM employees WHERE emp_id = $1`;

  try {
    const result = await pool.query(query, [id]);

    if (result.rowCount === 0) {
      return res.status(404).json({
        success: false,
        error: `Employee with id ${id} not found`,
      });
    }

    res.status(200).json({
      success: true,
      data: result.rows[0],
    });
  } catch (err) {
    console.error("Error finding employee with id", id, err.message);
    res.status(500).json({
      success: false,
      error: err.message,
    });
  }
});

// Insert row to database
app.post("/api/employees", async (req, res) => {
  const { fname, lname, email, dept, salary } = req.body;

  // basic validation
  if (!fname || !lname || !email || !dept || salary === undefined) {
    return res.status(400).json({
      success: false,
      error: "fname, lname, email, dept, and salary are required",
    });
  }

  try {
    const result = await pool.query(
      `INSERT INTO employees (fname, lname, email, dept, salary)
        values ($1, $2, $3, $4, $5)
        RETURNING emp_id, fname, lname`,
      [fname, lname, email, dept, salary],
    );
    res.status(200).json({
      success: true,
      data: result.rows,
    });
  } catch (err) {
    console.error("error insering data:", err.message);
    res.status(500).json({
      success: false,
      error: err.message,
    });
  }
});

// Update row
app.put("/api/employees/:id", async (req, res) => {
  const { id } = req.params;
  const { fname, lname, email, dept, salary, hire_date } = req.body;

  // Validate id is a number
  if (!Number.isInteger(Number(id))) {
    return res.status(400).json({
      success: false,
      error: "Invalid employee id",
    });
  }

  // Build dynamic SET clause for only provided fields
  const fields = [];
  const values = [];
  let idx = 1;

  const addField = (col, val) => {
    if (val !== undefined) {
      fields.push(`${col} = $${idx++}`);
      values.push(val);
    }
  };

  addField("fname", fname);
  addField("lname", lname);
  addField("email", email);
  addField("dept", dept);
  addField("salary", salary);
  addField("hire_date", hire_date);

  if (fields.length === 0) {
    return res.status(400).json({
      success: false,
      error: "No fields provided to update",
    });
  }

  // Always update the updated_at timestamp
  fields.push(`updated_at = CURRENT_TIMESTAMP`);
  values.push(id); // for the WHERE clause

  const query = `
    UPDATE employees
    SET ${fields.join(", ")}
    WHERE emp_id = $${idx}
    RETURNING emp_id, fname, lname, email, dept, salary, hire_date, created_at, updated_at
  `;

  try {
    const result = await pool.query(query, values);

    if (result.rowCount === 0) {
      return res.status(404).json({
        success: false,
        error: `Employee with id ${id} not found`,
      });
    }

    res.status(200).json({
      success: true,
      data: result.rows[0],
    });
  } catch (err) {
    if (err.code === "23505") {
      return res.status(409).json({
        success: false,
        error: "An employee with this email already exists",
      });
    }
    console.error("Error updating employee:", err.message);
    res.status(500).json({
      success: false,
      error: err.message,
    });
  }
});

app.delete("/api/employees/:id", async (req, res) => {
  const { id } = req.params;

  // Validate id is a number
  if (!Number.isInteger(Number(id))) {
    return res.status(400).json({
      success: false,
      error: "Invalid employee id",
    });
  }

  const query = `DELETE FROM employees WHERE emp_id = $1 RETURNING emp_id, fname, lname, email`;

  try {
    const result = await pool.query(query, [id]);

    if (result.rowCount === 0) {
      return res.status(404).json({
        success: false,
        error: `Employee with id ${id} not found`,
      });
    }

    res.status(200).json({
      success: true,
      message: `Deleted employee with id ${id}`,
      data: result.rows[0],
    });
  } catch (err) {
    console.error("Error finding employee with id", id, err.message);
    res.status(500).json({
      success: false,
      error: err.message,
    });
  }
});

app.listen(process.env.PORT || 3000, () => {
  "server running on http://localhost:3000";
});
