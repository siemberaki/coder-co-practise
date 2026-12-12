terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.76"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "sttfstate92a19012"
    container_name       = "tfstate"
    key                  = "aks-pipeline-demo.tfstate"
  }
}

provider "azurerm" {
  features {}
}