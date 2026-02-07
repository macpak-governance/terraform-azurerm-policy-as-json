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
}

variables {
  policy_definitions_folder = "tests/fixtures/policies"
  policy_initiatives_folder = "tests/fixtures/initiatives"
}


# Test basic policy definition creation
run "test_policy_definitions" {
  command = plan

  # Test that policy definitions are created correctly
  assert {
    condition     = length(azurerm_policy_definition.this) == 2
    error_message = "Expected 2 policy definitions to be created"
  }

  # Test policy with explicit name
  assert {
    condition     = azurerm_policy_definition.this["test-policy"].name == "test-require-tag"
    error_message = "Policy name should use explicit name from JSON"
  }

  # Test policy with derived name (nested folder)
  assert {
    condition     = azurerm_policy_definition.this["nested_nested-policy"].name == "nested_nested-policy"
    error_message = "Nested policy name should be derived from file path"
  }

  # Test policy rule is properly encoded
  assert {
    condition     = can(jsondecode(azurerm_policy_definition.this["test-policy"].policy_rule))
    error_message = "Policy rule should be valid JSON"
  }

  # Test parameters are properly encoded
  assert {
    condition     = can(jsondecode(azurerm_policy_definition.this["test-policy"].parameters))
    error_message = "Policy parameters should be valid JSON"
  }

  # Test metadata is properly encoded
  assert {
    condition     = can(jsondecode(azurerm_policy_definition.this["test-policy"].metadata))
    error_message = "Policy metadata should be valid JSON"
  }

  # Test policy properties extraction for full ARM template
  assert {
    condition     = azurerm_policy_definition.this["nested_nested-policy"].display_name == "Nested Policy Test"
    error_message = "Should extract properties from ARM template format"
  }

  # Test default values
  assert {
    condition     = azurerm_policy_definition.this["test-policy"].policy_type == "Custom"
    error_message = "Should use explicit policyType from JSON"
  }

  assert {
    condition     = azurerm_policy_definition.this["nested_nested-policy"].mode == "All"
    error_message = "Should use mode from JSON properties"
  }
}

# Test with management group ID
run "test_management_group_scope" {
  command = plan

  variables {
    management_group_id = "/providers/Microsoft.Management/managementGroups/groupIdValue"
  }

  # Test that management group ID is applied to policy definitions
  assert {
    condition     = azurerm_policy_definition.this["test-policy"].management_group_id == "/providers/Microsoft.Management/managementGroups/groupIdValue"
    error_message = "Management group ID should be applied to policy definitions"
  }

  # Test that subscription-scoped policy set definitions are not created
  assert {
    condition     = length(azurerm_policy_set_definition.this) == 0
    error_message = "Subscription-scoped policy set definitions should not be created when management_group_id is set"
  }

  # Test that management group-scoped policy set definitions are created
  assert {
    condition     = length(azurerm_management_group_policy_set_definition.this) == 2
    error_message = "Management group-scoped policy set definitions should be created when management_group_id is set"
  }
}

# Test resource creation verifies locals indirectly
run "test_resource_creation" {
  command = plan

  # Test that the correct number of resources are created (verifies file discovery)
  assert {
    condition     = length(azurerm_policy_definition.this) == 2
    error_message = "Should find and create 2 policy definitions from fixtures"
  }

  # Test that nested policy key transformation works
  assert {
    condition     = contains(keys(azurerm_policy_definition.this), "nested_nested-policy")
    error_message = "Nested policy key should be transformed correctly (/ to _ and .json removed)"
  }

  # Test that initiatives are created (verifies initiative file discovery)
  assert {
    condition     = length(azurerm_policy_set_definition.this) == 2
    error_message = "Should find and create 2 policy set definitions from fixtures"
  }
}

# Test error conditions
run "test_empty_folders" {
  command = plan

  variables {
    policy_definitions_folder = "tests/fixtures/empty"
    policy_initiatives_folder = "tests/fixtures/empty"
  }

  # Test graceful handling of empty folders
  assert {
    condition     = length(azurerm_policy_definition.this) == 0
    error_message = "Should handle empty policy folders gracefully"
  }

  assert {
    condition     = length(azurerm_policy_set_definition.this) == 0
    error_message = "Should handle empty initiative folders gracefully"
  }
}

# Test that non-existent folders are handled gracefully (same as empty folders)
# fileset() returns empty set for non-existent folders, resulting in 0 resources
run "test_nonexistent_folders" {
  command = plan

  variables {
    policy_definitions_folder = "tests/fixtures/nonexistent"
    policy_initiatives_folder = "tests/fixtures/nonexistent"
  }

  assert {
    condition     = length(azurerm_policy_definition.this) == 0
    error_message = "Should handle non-existent policy folders gracefully"
  }

  assert {
    condition     = length(azurerm_policy_set_definition.this) == 0
    error_message = "Should handle non-existent initiative folders gracefully"
  }
}