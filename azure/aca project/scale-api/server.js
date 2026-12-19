const express = require("express");

const app = express();
const PORT = process.env.PORT || 3000;

// Health check endpoint
app.get("/health", (req, res) => {
  res.json({ status: "ok", timestamp: new Date().toISOString() });
});

// Simulates CPU-bound work for ~500ms
app.get("/work", (req, res) => {
  const start = Date.now();
  // Simulate CPU-bound work for ~500ms
  while (Date.now() - start < 500) {
    Math.sqrt(Math.random() * 999999);
  }
  res.json({
    message: "Work complete",
    durationMs: Date.now() - start,
    hostname: require("os").hostname(),
  });
});

app.listen(PORT, () => {
  console.log(`scale-api listening on port ${PORT}`);
});