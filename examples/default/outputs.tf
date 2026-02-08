output "policy_definitions" {
  description = "Map of created Azure policy definitions"
  value       = module.policy_library.policy_definitions
}

output "policy_set_definitions" {
  description = "Map of created Azure policy set definitions (initiatives)"
  value       = module.policy_library.policy_set_definitions
}

output "management_group_policy_set_definitions" {
  description = "Map of created Azure management group policy set definitions (initiatives)"
  value       = module.policy_library.management_group_policy_set_definitions
}

output "policy_definition_ids" {
  description = "Map of policy definition names to their resource IDs"
  value       = module.policy_library.policy_definition_ids
}

output "policy_set_definition_ids" {
  description = "Map of policy set definition names to their resource IDs"
  value       = module.policy_library.policy_set_definition_ids
}