import express from "express";
import dotenv from "dotenv";

dotenv.config();

const app = express();

app.get("/", (_req, res) => {
  res.status(200).json({
    status: 200,
    message: "server up and running...!!",
  });
});

app.listen(3000, () => "server running on http://localhost:3000");
