
const http = require("http");

const port = 3000;

// Create an HTTP server that responds with JSON
const server = http.createServer((req, res) => {
  res.writeHead(200, { "Content-Type": "application/json" });
  res.end(JSON.stringify({
    message: "Hello from AKS!",
    version: "1.0.0",
    timestamp: new Date().toISOString()
  }));
});

server.listen(port, () => {
  console.log(`Server running on port ${port}`);
});