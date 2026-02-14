terraform {
  required_version = ">= 1.7"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.71, < 5.0"
    }
  }
}

# Configure the AzureRM Provider
provider "azurerm" {
  features {}
}

# Example usage of the Azure Policy as JSON module with nested folder structure
module "policy_library" {
  source = "../.."
  # For registry usage:
  # source  = "macpak-governance/policy-as-json/azurerm"
  # version = "~> 0.1"

  # Required: Path to nested policy definitions folder
  policy_definitions_folder = "./policies"

  # Required: Path to nested policy initiatives folder
  policy_initiatives_folder = "./initiatives"

  # Optional: Management group ID (leave empty for subscription scope)
  management_group_id = ""
}
