resource "azurerm_policy_definition" "this" {
  for_each = local.policy_props

  # Keep name stable across runs; prefer explicit .name in JSON, else derive from filename
  name                = coalesce(try(each.value.name, null), each.key)
  display_name        = try(each.value.displayName, null)
  description         = try(each.value.description, null)
  policy_type         = try(each.value.policyType, "Custom")
  mode                = try(each.value.mode, "All")
  management_group_id = var.management_group_id

  # azurerm expects JSON strings here
  policy_rule = jsonencode(try(each.value.policyRule, {}))
  parameters  = try(jsonencode(each.value.parameters), null)
  metadata    = try(jsonencode(each.value.metadata), null)

  # Ensures correct destroy ordering: when a policy is removed, Terraform will
  # first update any initiatives referencing it, then delete the policy.
  # See: https://github.com/hashicorp/terraform-provider-azurerm/issues/15615
  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_policy_set_definition" "this" {
  for_each = { for k, v in local.initiative_props : k => v if !local.mg_is_set }

  name         = coalesce(try(each.value.name, null), each.key)
  display_name = try(each.value.displayName, null)
  description  = try(each.value.description, null)
  policy_type  = try(each.value.policyType, "Custom")

  parameters = try(jsonencode(each.value.parameters), null)
  metadata   = try(jsonencode(each.value.metadata), null)

  # Convert policyDefinitions array to policy_definition_reference blocks
  # For custom policies created by this module, we use the resource ID from
  # azurerm_policy_definition.this to create an implicit dependency.
  # This ensures initiatives are destroyed BEFORE their referenced definitions.
  dynamic "policy_definition_reference" {
    for_each = try(each.value.policyDefinitions, [])
    content {
      # Try to resolve the policy name from the policyDefinitionId and look up
      # the actual resource. If it's a custom policy we created, use its ID.
      # Otherwise, use the original policyDefinitionId (for built-in policies).
      policy_definition_id = try(
        azurerm_policy_definition.this[
          local.policy_name_to_key[
            reverse(split("/", policy_definition_reference.value.policyDefinitionId))[0]
          ]
        ].id,
        policy_definition_reference.value.policyDefinitionId
      )
      reference_id       = try(policy_definition_reference.value.policyDefinitionReferenceId, null)
      parameter_values   = try(jsonencode(policy_definition_reference.value.parameters), null)
      policy_group_names = try(policy_definition_reference.value.groupNames, null)
    }
  }

  # Convert policyDefinitionGroups array to policy_definition_group blocks
  dynamic "policy_definition_group" {
    for_each = try(each.value.policyDefinitionGroups, [])
    content {
      name                            = policy_definition_group.value.name
      display_name                    = try(policy_definition_group.value.displayName, policy_definition_group.value.name)
      category                        = try(policy_definition_group.value.category, null)
      description                     = try(policy_definition_group.value.description, null)
      additional_metadata_resource_id = try(policy_definition_group.value.additionalMetadataId, null)
    }
  }
}

resource "azurerm_management_group_policy_set_definition" "this" {
  for_each = { for k, v in local.initiative_props : k => v if local.mg_is_set }

  name         = coalesce(try(each.value.name, null), each.key)
  display_name = try(each.value.displayName, null)
  description  = try(each.value.description, null)
  policy_type  = try(each.value.policyType, "Custom")

  parameters = try(jsonencode(each.value.parameters), null)
  metadata   = try(jsonencode(each.value.metadata), null)

  management_group_id = var.management_group_id

  # Convert policyDefinitions array to policy_definition_reference blocks
  # For custom policies created by this module, we use the resource ID from
  # azurerm_policy_definition.this to create an implicit dependency.
  # This ensures initiatives are destroyed BEFORE their referenced definitions.
  dynamic "policy_definition_reference" {
    for_each = try(each.value.policyDefinitions, [])
    content {
      # Try to resolve the policy name from the policyDefinitionId and look up
      # the actual resource. If it's a custom policy we created, use its ID.
      # Otherwise, use the original policyDefinitionId (for built-in policies).
      policy_definition_id = try(
        azurerm_policy_definition.this[
          local.policy_name_to_key[
            reverse(split("/", policy_definition_reference.value.policyDefinitionId))[0]
          ]
        ].id,
        policy_definition_reference.value.policyDefinitionId
      )
      reference_id       = try(policy_definition_reference.value.policyDefinitionReferenceId, null)
      parameter_values   = try(jsonencode(policy_definition_reference.value.parameters), null)
      policy_group_names = try(policy_definition_reference.value.groupNames, null)
    }
  }

  # Convert policyDefinitionGroups array to policy_definition_group blocks
  dynamic "policy_definition_group" {
    for_each = try(each.value.policyDefinitionGroups, [])
    content {
      name                            = policy_definition_group.value.name
      display_name                    = try(policy_definition_group.value.displayName, policy_definition_group.value.name)
      category                        = try(policy_definition_group.value.category, null)
      description                     = try(policy_definition_group.value.description, null)
      additional_metadata_resource_id = try(policy_definition_group.value.additionalMetadataId, null)
    }
  }
}
