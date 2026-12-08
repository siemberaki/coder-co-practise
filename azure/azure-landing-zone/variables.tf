variable "location" {
  description = "The Azure region for resource deployments"
  type        = string
  default     = "eastus"
}

variable "root_name" {
  description = "Display name prefix for management groups"
  type        = string
  default     = "ALZ"
}

variable "root_id" {
  description = "Short ID prefix for management group IDs"
  type        = string
  default     = "alz"
}