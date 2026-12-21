import express from "express";
import dotenv from "dotenv";
import { Pool } from "pg";

dotenv.config();

const app = express();

app.use(express.json());
app.use(express.urlencoded({ extended: true }));

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});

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
      message: result.rows,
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

app.listen(process.env.PORT || 3000, () => {
  "server running on http://localhost:3000";
});
