mock_provider "azurerm" {
  # Generate fake values already during plan so assertions see them.
  override_during = plan

  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id = "11111111-1111-1111-1111-111111111111"
      client_id = "22222222-2222-2222-2222-222222222222"
      object_id = "33333333-3333-3333-3333-333333333333"
    }
  }

  mock_resource "azurerm_policy_definition" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyDefinitions/mock-policy-id"
    }
  }

  mock_resource "azurerm_policy_set_definition" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policySetDefinitions/mock-policy-set-id"
    }
  }

  mock_resource "azurerm_management_group_policy_set_definition" {
    defaults = {
      id = "/providers/Microsoft.Management/managementGroups/mock-mg/providers/Microsoft.Authorization/policySetDefinitions/mock-policy-set-id"
    }
  }
}
variables {
  policy_definitions_folder = "tests/fixtures/policies"
  policy_initiatives_folder = "tests/fixtures/initiatives"
}

# Test policy set definitions (initiatives) at subscription scope
run "test_subscription_policy_set_definitions" {
  command = plan

  # Test that subscription-scoped policy set definitions are created
  assert {
    condition     = length(azurerm_policy_set_definition.this) == 2
    error_message = "Expected 2 subscription-scoped policy set definitions to be created"
  }

  # Test that management group-scoped policy set definitions are not created
  assert {
    condition     = length(azurerm_management_group_policy_set_definition.this) == 0
    error_message = "Management group-scoped policy set definitions should not be created when management_group_id is empty"
  }

  # Test policy set definition properties
  assert {
    condition     = azurerm_policy_set_definition.this["test-initiative"].name == "test-security-initiative"
    error_message = "Policy set definition should use explicit name from JSON"
  }

  assert {
    condition     = azurerm_policy_set_definition.this["test-initiative"].display_name == "Test Security Initiative"
    error_message = "Policy set definition should have correct display name"
  }

  # Test that policy definition references are created correctly
  assert {
    condition     = length(azurerm_policy_set_definition.this["test-initiative"].policy_definition_reference) == 1
    error_message = "Policy set definition should have exactly 1 policy definition reference"
  }

  # Note: The policy_definition_id is now dynamically resolved to use the actual
  # resource ID from azurerm_policy_definition.this when referencing custom policies.
  # This creates proper dependencies for destruction ordering.
  # With mock provider, both resources get the same mock ID, so we verify they match.
  # In real deployment, this ensures the initiative references the actual policy resource.
  assert {
    condition     = azurerm_policy_set_definition.this["test-initiative"].policy_definition_reference[0].policy_definition_id == "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyDefinitions/mock-policy-id"
    error_message = "Policy definition reference should use the mocked resource ID (verifies dynamic resolution is working)"
  }

  assert {
    condition     = can(jsondecode(azurerm_policy_set_definition.this["test-initiative"].policy_definition_reference[0].parameter_values))
    error_message = "Policy definition reference parameter values should be valid JSON"
  }

  assert {
    condition     = contains(azurerm_policy_set_definition.this["test-initiative"].policy_definition_reference[0].policy_group_names, "Security")
    error_message = "Policy definition reference should include Security group"
  }

  # Test that policy definition groups are created correctly
  assert {
    condition     = length(azurerm_policy_set_definition.this["test-initiative"].policy_definition_group) == 1
    error_message = "Test initiative should have exactly 1 policy definition group"
  }

  # Test policy definition group properties from fixture
  assert {
    condition     = contains([for group in azurerm_policy_set_definition.this["test-initiative"].policy_definition_group : group.name], "Security")
    error_message = "Policy definition group should contain Security group"
  }

  assert {
    condition     = contains([for group in azurerm_policy_set_definition.this["test-initiative"].policy_definition_group : group.display_name if group.name == "Security"], "Security Controls")
    error_message = "Security group should have correct display name"
  }

  assert {
    condition     = contains([for group in azurerm_policy_set_definition.this["test-initiative"].policy_definition_group : group.category if group.name == "Security"], "Security")
    error_message = "Security group should have correct category"
  }

  assert {
    condition     = contains([for group in azurerm_policy_set_definition.this["test-initiative"].policy_definition_group : group.description if group.name == "Security"], "Policies that enforce security requirements")
    error_message = "Security group should have correct description"
  }

  assert {
    condition     = contains([for group in azurerm_policy_set_definition.this["test-initiative"].policy_definition_group : group.additional_metadata_resource_id if group.name == "Security"], "/providers/Microsoft.PolicyInsights/policyMetadata/security_baseline")
    error_message = "Security group should have correct additional metadata resource ID"
  }
}

# Test policy set definitions at management group scope
run "test_management_group_policy_set_definitions" {
  command = plan

  variables {
    management_group_id = "/providers/Microsoft.Management/managementGroups/groupIdValue"
  }

  # Test that management group-scoped policy set definitions are created
  assert {
    condition     = length(azurerm_management_group_policy_set_definition.this) == 2
    error_message = "Expected 2 management group-scoped policy set definitions to be created"
  }

  # Test that subscription-scoped policy set definitions are not created
  assert {
    condition     = length(azurerm_policy_set_definition.this) == 0
    error_message = "Subscription-scoped policy set definitions should not be created when management_group_id is set"
  }

  # Test management group policy set definition properties
  assert {
    condition     = azurerm_management_group_policy_set_definition.this["test-initiative"].name == "test-security-initiative"
    error_message = "Management group policy set definition should use explicit name from JSON"
  }

  assert {
    condition     = azurerm_management_group_policy_set_definition.this["test-initiative"].management_group_id == "/providers/Microsoft.Management/managementGroups/groupIdValue"
    error_message = "Management group policy set definition should have correct management group ID"
  }
}

# Test policy definition groups functionality
run "test_policy_definition_groups" {
  command = plan

  variables {
    policy_definitions_folder = "examples/default/policies"
    policy_initiatives_folder = "examples/default/initiatives"
  }

  # Test that policy set definitions with groups are created
  assert {
    condition     = length(azurerm_policy_set_definition.this) == 1
    error_message = "Expected 1 policy set definition to be created from example"
  }

  # Test that policy definition groups are created correctly
  assert {
    condition     = length(azurerm_policy_set_definition.this["tag-governance"].policy_definition_group) == 1
    error_message = "Tag governance initiative should have exactly 1 policy definition group"
  }

  # Test policy definition group properties
  assert {
    condition     = contains([for group in azurerm_policy_set_definition.this["tag-governance"].policy_definition_group : group.name], "Tags")
    error_message = "Policy definition group should contain Tags group"
  }

  assert {
    condition     = contains([for group in azurerm_policy_set_definition.this["tag-governance"].policy_definition_group : group.category if group.name == "Tags"], "Tags")
    error_message = "Tags group should have correct category"
  }

  assert {
    condition     = contains([for group in azurerm_policy_set_definition.this["tag-governance"].policy_definition_group : group.description if group.name == "Tags"], "Policies for enforcing and managing tags on Azure resources")
    error_message = "Tags group should have correct description"
  }

  # Test that display_name defaults to name when not specified
  assert {
    condition     = contains([for group in azurerm_policy_set_definition.this["tag-governance"].policy_definition_group : group.display_name if group.name == "Tags"], "Tags")
    error_message = "Tags group display_name should default to name"
  }
}