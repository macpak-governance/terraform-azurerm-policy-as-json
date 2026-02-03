output "policy_definitions" {
  description = "Map of created Azure policy definitions"
  value       = azurerm_policy_definition.this
}

output "policy_set_definitions" {
  description = "Map of created Azure policy set definitions (initiatives)"
  value       = azurerm_policy_set_definition.this
}

output "management_group_policy_set_definitions" {
  description = "Map of created Azure management group policy set definitions (initiatives)"
  value       = azurerm_management_group_policy_set_definition.this
}

output "policy_definition_ids" {
  description = "Map of policy definition names to their resource IDs"
  value = {
    for k, v in azurerm_policy_definition.this : k => v.id
  }
}

output "policy_set_definition_ids" {
  description = "Map of policy set definition names to their resource IDs"
  value = merge(
    {
      for k, v in azurerm_policy_set_definition.this : k => v.id
    },
    {
      for k, v in azurerm_management_group_policy_set_definition.this : k => v.id
    }
  )
}