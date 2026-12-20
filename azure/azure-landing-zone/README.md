# Deploy an Azure Landing Zone with Terraform

This project demonstrates how to deploy an enterprise-ready organization foundation (known as the Azure Landing Zone) using Terraform. It establishes a multi-level management group hierarchy designed to apply security policies and governance across multiple Azure subscriptions automatically.

## Project Architecture

The management group hierarchy deployed in this project includes:

- **Intermediate Root Group** (Your Main Organization Group)
  - **Platform Group**: Holds shared cloud services.
    - Identity
    - Management
    - Connectivity (Networking)
  - **Landing Zones Group**: Holds business application workloads.
    - Corp (Internal corporate applications)
    - Online (Public-facing applications)
  - **Decommissioned Group**: Holds retired accounts.
  - **Sandbox Group**: For safe testing and development.

## Tech Stack

- **Cloud Provider**: Microsoft Azure
- **Infrastructure as Code (IaC)**: Terraform
- **Shell**: Git Bash (Windows) or Terminal
- **CLI Tools**: Azure CLI

## Prerequisites

Before deploying, ensure you have:
1. An active Azure Account with permissions to create Management Groups at the Root level.
2. Terraform installed locally.
3. Azure CLI installed.

## How to Deploy

Follow these steps to deploy the infrastructure:

1. **Clone this repository** and navigate to the project directory:
   ```bash
   git clone <your-repo-url>
   cd <your-repo-name>
   ```

2. **Log in to Azure** using the Azure CLI:
   ```bash
   az login
   ```

3. **Initialize Terraform** to download the Azure RM provider:
   ```bash
   terraform init
   ```

4. **Generate a preview** of the cloud resources to be created:
   ```bash
   terraform plan
   ```

5. **Deploy the infrastructure** to your Azure account:
   ```bash
   terraform apply
   ```

## Key Learning Outcomes

- Scaled subscription management using hierarchy trees.
- Defined resource configurations cleanly using Infrastructure as Code.
- Prepared a secure blueprint ready for enterprise applications.
