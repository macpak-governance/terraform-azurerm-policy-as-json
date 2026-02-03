output "policy_definitions" {
  description = "Map of created Azure policy definitions"
  value       = module.azure_policy.policy_definitions
}

output "policy_set_definitions" {
  description = "Map of created Azure policy set definitions (initiatives)"
  value       = module.azure_policy.policy_set_definitions
}

output "management_group_policy_set_definitions" {
  description = "Map of created Azure management group policy set definitions (initiatives)"
  value       = module.azure_policy.management_group_policy_set_definitions
}

output "policy_definition_ids" {
  description = "Map of policy definition names to their resource IDs"
  value       = module.azure_policy.policy_definition_ids
}

output "policy_set_definition_ids" {
  description = "Map of policy set definition names to their resource IDs"
  value       = module.azure_policy.policy_set_definition_ids
}

# Additional outputs to demonstrate nested structure
output "security_policies" {
  description = "Security policy definitions created from nested structure"
  value = {
    for k, v in module.azure_policy.policy_definitions : k => v
    if can(regex("^security_", k))
  }
}

output "compute_policies" {
  description = "Compute policy definitions created from nested structure"
  value = {
    for k, v in module.azure_policy.policy_definitions : k => v
    if can(regex("^compute_", k))
  }
}