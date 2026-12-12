# AKS CI/CD Pipeline Demo

This project demonstrates an end-to-end Azure DevOps CI/CD workflow for deploying a containerized Node.js application to Azure Kubernetes Service (AKS).

The pipeline validates and plans the Azure infrastructure with Terraform, builds and publishes a Docker image to Azure Container Registry (ACR), and deploys the application to AKS using Kubernetes manifests.

## Project Outcomes

- Provisioned an Azure resource group for the demo environment.
- Created an Azure Container Registry to store versioned application images.
- Created a single-node AKS cluster with a system-assigned managed identity.
- Granted the AKS kubelet identity `AcrPull` access to ACR.
- Automated infrastructure validation with `terraform init`, `terraform validate`, and `terraform plan`.
- Built a Node.js application image and pushed it to ACR using the Azure DevOps build ID as the image tag.
- Published the Kubernetes manifests as a pipeline artifact.
- Created the ACR image-pull secret in AKS during deployment.
- Deployed two application replicas behind a public `LoadBalancer` service.
- Ran the Azure DevOps stages successfully: **Validate Infrastructure**, **Build and Push**, and **Deploy to AKS**.

## Architecture

```mermaid
flowchart LR
    Developer[Developer] -->|Push to main| ADO[Azure DevOps Pipeline]
    ADO -->|Validate infrastructure| TF[Terraform]
    TF --> RG[Azure Resource Group]
    TF --> ACR[Azure Container Registry]
    TF --> AKS[Azure Kubernetes Service]

    ADO -->|Build and push| Docker[Docker Image]
    Docker --> ACR
    ACR -->|AcrPull| AKS
    ADO -->|Deploy manifests| K8S[Kubernetes Deployment and Service]
    K8S --> AKS
    AKS --> Users[Application Users]
```

The application exposes a JSON response on port `3000` and is accessible externally on port `80` through a Kubernetes `LoadBalancer` service.

## Repository Structure

```text
azure/aks-pipeline-demo/
|-- Dockerfile                 # Container image definition
|-- package.json               # Node.js package metadata and start command
|-- server.js                  # HTTP application listening on port 3000
|-- azure-pipelines.yml        # Validate, build, and deploy pipeline
|-- main.tf                    # Resource group, ACR, AKS, and IAM resources
|-- providers.tf               # AzureRM provider and Terraform backend
|-- variables.tf               # Infrastructure defaults
|-- outputs.tf                 # Cluster, registry, and resource outputs
`-- manifests/
    |-- deployment.yml         # Two-replica Kubernetes Deployment
    `-- service.yml            # External LoadBalancer Service
```

## Azure Resources

| Resource | Purpose |
|---|---|
| Resource group | Organizes and contains the demo infrastructure |
| Azure Container Registry | Stores Docker images built by Azure DevOps |
| AKS cluster | Runs the containerized application |
| System-assigned managed identity | Gives AKS a platform-managed identity |
| `AcrPull` role assignment | Allows the AKS kubelet identity to pull ACR images |
| Public LoadBalancer | Exposes the application outside the cluster |

Default Terraform values include:

- Resource group: `rg-aks-pipeline-demo`
- AKS cluster: `aks-pipeline-demo`
- ACR: `acrpipelinedemo`
- Location: `uksouth`
- AKS location: `ukwest`
- Node size: `Standard_D4as_v7`
- Initial node count: `1`

The ACR name must be globally unique before deploying the project to a new Azure subscription.

## Application

The Node.js service listens on port `3000` and returns a JSON response containing a greeting, application version, and timestamp.

Example response:

```json
{
  "message": "Hello from AKS!",
  "version": "1.0.0",
  "timestamp": "2026-12-12T08:11:49.722Z"
}
```

The Kubernetes Deployment creates two replicas and configures CPU and memory requests and limits. It also includes an HTTP readiness probe for the `/` endpoint.

## CI/CD Pipeline

The pipeline is triggered automatically by commits to the `main` branch.

### 1. Validate Infrastructure

- Runs on `ubuntu-latest`.
- Authenticates to Azure using an Azure Resource Manager service connection.
- Initializes Terraform.
- Validates the Terraform configuration.
- Creates a Terraform execution plan.

### 2. Build and Push

- Builds the Docker image from `Dockerfile`.
- Authenticates to ACR through a Docker registry service connection.
- Tags the image with the Azure DevOps build ID.
- Pushes the image to `acrpipelinedemo.azurecr.io`.
- Publishes `manifests/` as the `manifests` pipeline artifact.

### 3. Deploy to AKS

- Downloads the Kubernetes manifest artifact.
- Creates or updates the `acr-auth-secret` image-pull secret.
- Deploys `deployment.yml` and `service.yml` to AKS.
- Replaces the manifest image placeholder with the newly built build-ID tag.

## Prerequisites

Install or configure the following before running the project:

- An Azure subscription
- Azure CLI
- Terraform `1.9.0` or newer
- Docker
- Node.js `20`
- `kubectl`
- An Azure DevOps organization and project
- Contributor access to the target subscription or resource group
- A GitHub or Azure Repos repository connection

## Azure DevOps Service Connections

Create these service connections in **Project settings > Service connections**:

| Service connection name | Type | Pipeline variable |
|---|---|---|
| `azure-service-connection` | Azure Resource Manager | `azureServiceConnection` |
| `acr-service-connection` | Docker Registry | `dockerRegistryServiceConnection` |
| `aks-service-connection` | Kubernetes | `kubernetesServiceConnection` |

The pipeline also requires access to the configured Terraform backend storage account:

- Resource group: `rg-terraform-state`
- Storage account: `sttfstate92a19012`
- Container: `tfstate`
- State key: `aks-pipeline-demo.tfstate`

## Local Setup

Run the application locally:

```bash
cd azure/aks-pipeline-demo
npm install --production
npm start
```

Open `http://localhost:3000`.

Build and run the image locally:

```bash
docker build -t aks-pipeline-demo:local .
docker run --rm -p 3000:3000 aks-pipeline-demo:local
```

## Provision Infrastructure

From the project directory:

```bash
az login
az account set --subscription "<subscription-id>"

terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Retrieve the AKS credentials after Terraform completes:

```bash
az aks get-credentials \
  --resource-group rg-aks-pipeline-demo \
  --name aks-pipeline-demo

kubectl get nodes
```

## Run the Pipeline

1. Add this directory to the Azure Repos repository used by the project.
2. Create the three service connections listed above.
3. Create a pipeline from `azure-pipelines.yml`.
4. Grant the pipeline access to each service connection.
5. Commit and push to `main`.
6. Open **Pipelines** in Azure DevOps and monitor the stages:
   - Validate Infrastructure
   - Build and Push
   - Deploy to AKS

## Verify the Deployment

Check the workload and service after the deployment stage completes:

```bash
kubectl get pods
kubectl get deployment aks-pipeline-demo
kubectl get service aks-pipeline-demo
kubectl get all
```

To get the external application address:

```bash
kubectl get service aks-pipeline-demo \
  --output jsonpath='{.status.loadBalancer.ingress[0].ip}'
```

Open `http://<external-ip>` in a browser or test it with:

```bash
curl http://<external-ip>
```

## Troubleshooting

| Problem | Resolution |
|---|---|
| Terraform authentication fails | Verify Azure DevOps service connection permissions and OIDC configuration |
| Terraform state cannot be accessed | Confirm backend resource names and storage account access |
| Docker push fails | Check the Docker registry service connection and ACR login |
| AKS cannot pull the image | Confirm the `AcrPull` role assignment and image-pull secret |
| Service has no external IP | Wait for Azure to provision the LoadBalancer and then run `kubectl get service` again |
| Application pod is not ready | Inspect logs and events with `kubectl describe pod` and `kubectl logs` |

Useful commands:

```bash
kubectl describe deployment aks-pipeline-demo
kubectl describe pod -l app=aks-pipeline-demo
kubectl logs -l app=aks-pipeline-demo
kubectl get events --sort-by=.lastTimestamp
```

## Implementation Evidence

The completed implementation demonstrates:

- A successful Azure DevOps pipeline run with both pipeline stages completed.
- A successful Kubernetes deployment job using the AKS environment.
- An Azure management group hierarchy where the project resources can be organized for governance.
- The infrastructure, image build, and application deployment working together across Azure and AKS.

## Cleanup

Delete the Kubernetes application without removing Azure infrastructure:

```bash
kubectl delete -f manifests
```

Destroy the Azure resources provisioned by Terraform:

```bash
terraform destroy
```

## Contributing

Contributions are welcome. Suggested improvements include:

- Adding automated application tests.
- Using Helm instead of plain Kubernetes manifests.
- Adding ACR image vulnerability scanning.
- Applying ingress, TLS, autoscaling, and network policies.
- Adding staging and production environments.
- Replacing Terraform backend credentials or static configuration with project variables and Workload Identity Federation.
- Adding monitoring with Azure Monitor and container logs.