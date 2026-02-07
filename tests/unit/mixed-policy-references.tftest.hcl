# Test mixed policy references - custom policies vs built-in policies
#
# This test validates the core dependency resolution logic:
# - Custom policies (created by this module) should resolve to actual resource IDs
# - Built-in policies (Azure native) should pass through unchanged
#
# This is critical for:
# 1. Proper destruction ordering (initiatives destroyed before their custom policies)
# 2. Not breaking references to Azure built-in policies

mock_provider "azurerm" {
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
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyDefinitions/mock-custom-policy-id"
    }
  }

  mock_resource "azurerm_policy_set_definition" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policySetDefinitions/mock-initiative-id"
    }
  }
}

variables {
  policy_definitions_folder = "tests/fixtures/policies"
  policy_initiatives_folder = "tests/fixtures/initiatives"
}

# Test that mixed initiatives correctly resolve custom vs built-in policies
run "test_mixed_policy_references" {
  command = plan

  # Verify the mixed initiative is created
  assert {
    condition     = contains(keys(azurerm_policy_set_definition.this), "mixed-initiative")
    error_message = "Mixed initiative should be created"
  }

  # Verify it has 2 policy references
  assert {
    condition     = length(azurerm_policy_set_definition.this["mixed-initiative"].policy_definition_reference) == 2
    error_message = "Mixed initiative should have exactly 2 policy definition references"
  }

  # Test 1: Custom policy reference should be resolved to the mock resource ID
  # The initiative references "/providers/Microsoft.Authorization/policyDefinitions/test-require-tag"
  # which matches our custom policy name, so it should resolve to the resource ID
  assert {
    condition     = azurerm_policy_set_definition.this["mixed-initiative"].policy_definition_reference[0].policy_definition_id == "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyDefinitions/mock-custom-policy-id"
    error_message = "Custom policy reference should be resolved to the actual resource ID (enables proper destroy ordering)"
  }

  # Test 2: Built-in policy reference should pass through unchanged
  # The initiative references "/providers/Microsoft.Authorization/policyDefinitions/06a78e20-9358-41c9-923c-fb736d382a4d"
  # which is a built-in Azure policy GUID, so it should NOT be resolved
  assert {
    condition     = azurerm_policy_set_definition.this["mixed-initiative"].policy_definition_reference[1].policy_definition_id == "/providers/Microsoft.Authorization/policyDefinitions/06a78e20-9358-41c9-923c-fb736d382a4d"
    error_message = "Built-in policy reference should pass through unchanged (not resolved to a resource)"
  }

  # Test 3: Verify reference_id is correctly mapped from policyDefinitionReferenceId
  assert {
    condition     = azurerm_policy_set_definition.this["mixed-initiative"].policy_definition_reference[0].reference_id == "CustomPolicyRef"
    error_message = "Custom policy reference_id should be mapped from policyDefinitionReferenceId"
  }

  assert {
    condition     = azurerm_policy_set_definition.this["mixed-initiative"].policy_definition_reference[1].reference_id == "BuiltInPolicyRef"
    error_message = "Built-in policy reference_id should be mapped from policyDefinitionReferenceId"
  }
}

# Test that policy groups are correctly assigned
run "test_mixed_initiative_groups" {
  command = plan

  # Verify both groups are created
  assert {
    condition     = length(azurerm_policy_set_definition.this["mixed-initiative"].policy_definition_group) == 2
    error_message = "Mixed initiative should have 2 policy definition groups"
  }

  # Verify Custom group exists
  assert {
    condition     = contains([for g in azurerm_policy_set_definition.this["mixed-initiative"].policy_definition_group : g.name], "Custom")
    error_message = "Mixed initiative should have Custom group"
  }

  # Verify BuiltIn group exists
  assert {
    condition     = contains([for g in azurerm_policy_set_definition.this["mixed-initiative"].policy_definition_group : g.name], "BuiltIn")
    error_message = "Mixed initiative should have BuiltIn group"
  }
}
