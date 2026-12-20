# HTTP API Autoscaling on Azure Container Apps (ACA)

This repository contains a containerized HTTP API deployed to **Azure Container Apps** and configured with event-driven autoscaling using **KEDA**.

## Architecture Overview
- **Host Platform**: Azure Container Apps (fully-managed serverless container environment built on Kubernetes)
- **Autoscaling Engine**: KEDA (Kubernetes Event-driven Autoscaling) using HTTP request rules
- **Deployment Model**: Azure CLI / Serverless Ingress

## Key Features
- **Zero-to-N Scaling**: Scale down to 0 instances during idle times to optimize costs, and scale up dynamically based on incoming load.
- **Concurrency-Based Triggers**: Custom scaling rules trigger new container instances when concurrent HTTP request thresholds are crossed.
- **Performance Validation**: Real-world load testing simulation to verify rapid scaling behaviors under traffic spikes.

## Setup & Deployment

### Prerequisites
- Azure CLI installed and configured
- Load testing tool (such as `hey`)

### 1. Deploy the Container App
Create the serverless container app with scaling limits configured:
```bash
az containerapp create \
  --name scale-api \
  --resource-group <YOUR_RESOURCE_GROUP> \
  --environment <YOUR_ENVIRONMENT> \
  --image <YOUR_CONTAINER_IMAGE> \
  --target-port 80 \
  --ingress external \
  --min-replicas 0 \
  --max-replicas 5
```

### 2. Configure the HTTP Scaling Rule
Set a scaling rule targeting concurrency limits to trigger scale-up actions when traffic hits the container:
```bash
az containerapp update \
  --name scale-api \
  --resource-group <YOUR_RESOURCE_GROUP> \
  --scale-rule-name http-rule \
  --scale-rule-type http \
  --scale-rule-metadata concurrentRequests=50
```

## Load Testing & Validation
To validate the autoscaling behavior, run a load test using the `hey` HTTP load generator to simulate concurrent connections:

```bash
# Run a 60-second test with 50 concurrent requests
hey -z 60s -c 50 https://<your-container-app-fqdn>/work
```

During the test, observe the container scale up dynamically from 0 replicas to match the incoming demand.

## Screenshots

### Container App Deployment
![Container App deployment](screenshots/aca-deployment.png)

### Health Check
![ACA health endpoint](screenshots/aca-health.png)

### Autoscaling Metrics
![Azure metrics for CPU usage and replica count](screenshots/aca-metrics.png)

### Work Completion
![Work completion response](screenshots/aca-work-complete.png)
