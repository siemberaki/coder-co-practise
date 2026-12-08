terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = "92a19012-98ae-46cd-b350-fd627b4ab599"
}
# Intermediate root management group - sits below the Tenant Root Group
resource "azurerm_management_group" "root" {
  name         = "${var.root_id}-root"
  display_name = "${var.root_name}"
}

# Platform branch - for shared infrastructure services
resource "azurerm_management_group" "platform" {
  name                       = "${var.root_id}-platform"
  display_name               = "${var.root_name} - Platform"
  parent_management_group_id = azurerm_management_group.root.id
}

# Landing Zones branch - for workload subscriptions
resource "azurerm_management_group" "landing_zones" {
  name                       = "${var.root_id}-landing-zones"
  display_name               = "${var.root_name} - Landing Zones"
  parent_management_group_id = azurerm_management_group.root.id
}
# --- Platform children ---

# Management - for Log Analytics, Automation, monitoring tools
resource "azurerm_management_group" "management" {
  name                       = "${var.root_id}-management"
  display_name               = "${var.root_name} - Management"
  parent_management_group_id = azurerm_management_group.platform.id
}

# Connectivity - for hub networking, DNS, ExpressRoute
resource "azurerm_management_group" "connectivity" {
  name                       = "${var.root_id}-connectivity"
  display_name               = "${var.root_name} - Connectivity"
  parent_management_group_id = azurerm_management_group.platform.id
}

# Identity - for Active Directory, Entra Domain Services
resource "azurerm_management_group" "identity" {
  name                       = "${var.root_id}-identity"
  display_name               = "${var.root_name} - Identity"
  parent_management_group_id = azurerm_management_group.platform.id
}

# --- Landing Zones children ---

# Corp - for workloads requiring corporate network connectivity
resource "azurerm_management_group" "corp" {
  name                       = "${var.root_id}-corp"
  display_name               = "${var.root_name} - Corp"
  parent_management_group_id = azurerm_management_group.landing_zones.id
}

# Online - for internet-facing workloads
resource "azurerm_management_group" "online" {
  name                       = "${var.root_id}-online"
  display_name               = "${var.root_name} - Online"
  parent_management_group_id = azurerm_management_group.landing_zones.id
}

# --- Root-level children ---

# Sandbox - for testing and exploration, isolated from production
resource "azurerm_management_group" "sandbox" {
  name                       = "${var.root_id}-sandbox"
  display_name               = "${var.root_name} - Sandbox"
  parent_management_group_id = azurerm_management_group.root.id
}

# Decommissioned - for retired subscriptions pending deletion
resource "azurerm_management_group" "decommissioned" {
  name                       = "${var.root_id}-decommissioned"
  display_name               = "${var.root_name} - Decommissioned"
  parent_management_group_id = azurerm_management_group.root.id
}
resource "azurerm_management_group_policy_assignment" "require_tag_rg" {
  name                 = "Require-Env-Tag-RG"
  management_group_id  = azurerm_management_group.landing_zones.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/96670d01-0a4d-4649-9c89-2d3abc0a5025"
  enforce              = true

  parameters = jsonencode({
    tagName = {
      value = "Environment"
    }
  })
}