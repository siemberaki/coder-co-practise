# Parameterize values so you can reuse this config across environments
variable "aks_location" {
  description = "Azure region for AKS with available node VM capacity"
  type        = string
  default     = "ukwest"
}

variable "node_vm_size" {
  description = "VM size for the AKS system node pool"
  type        = string
  default     = "Standard_D4as_v7"
}

variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "uksouth"
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "rg-aks-pipeline-demo"
}

variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
  default     = "aks-pipeline-demo"
}

variable "acr_name" {
  description = "Name of the Azure Container Registry (must be globally unique)"
  type        = string
  default     = "acrpipelinedemo"
}
