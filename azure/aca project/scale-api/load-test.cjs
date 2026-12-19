const { performance } = require('node:perf_hooks');

const url = process.argv[2] || 'https://scale-api-app.delightfulsea-e81da1a3.eastus.azurecontainerapps.io/work';
const total = 200;
const concurrency = 50;
let next = 0;
let failures = 0;
const statuses = {};
const durations = [];

async function worker() {
  while (next < total) {
    next++;
    const start = performance.now();
    try {
      const response = await fetch(url, { signal: AbortSignal.timeout(120000) });
      await response.arrayBuffer();
      statuses[response.status] = (statuses[response.status] || 0) + 1;
    } catch (error) {
      failures++;
      console.error(error.message);
    }
    durations.push(performance.now() - start);
  }
}

(async () => {
  const start = performance.now();
  await Promise.all(Array.from({ length: concurrency }, worker));
  const seconds = (performance.now() - start) / 1000;
  console.log(JSON.stringify({ requests: total, concurrency, seconds: +seconds.toFixed(2), requestsPerSecond: +(total / seconds).toFixed(2), averageMs: +(durations.reduce((a, b) => a + b, 0) / total).toFixed(2), statuses, failures }, null, 2));
  if (failures) process.exitCode = 1;
})();
