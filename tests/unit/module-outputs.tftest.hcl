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

# Test module outputs at subscription scope
run "test_outputs_subscription_scope" {
  command = plan

  # Test policy_definitions output
  assert {
    condition     = length(output.policy_definitions) == 2
    error_message = "policy_definitions output should contain 2 policy definitions"
  }

  assert {
    condition     = contains(keys(output.policy_definitions), "test-policy")
    error_message = "policy_definitions output should contain test-policy key"
  }

  # Test policy_set_definitions output (subscription scope)
  assert {
    condition     = length(output.policy_set_definitions) == 2
    error_message = "policy_set_definitions output should contain 2 policy set definitions at subscription scope"
  }

  # Test policy_definition_ids output
  assert {
    condition     = length(output.policy_definition_ids) == 2
    error_message = "policy_definition_ids output should contain 2 IDs"
  }

  # Test that IDs match between full objects and ID-only output
  assert {
    condition     = output.policy_definition_ids["test-policy"] == output.policy_definitions["test-policy"].id
    error_message = "policy_definition_ids should contain the same ID as the full resource"
  }
}

# Test module outputs at management group scope
run "test_outputs_management_group_scope" {
  command = plan

  variables {
    management_group_id = "/providers/Microsoft.Management/managementGroups/groupIdValue"
  }

  # Test policy_set_definitions output (should be empty at management group scope)
  assert {
    condition     = length(azurerm_policy_set_definition.this) == 0
    error_message = "policy_set_definitions output should be empty at management group scope"
  }

  # Test azurerm_management_group_policy_set_definition.this output
  assert {
    condition     = length(output.management_group_policy_set_definitions) == 2
    error_message = "management_group_policy_set_definitions output should contain 2 policy set definitions"
  }

  # Test policy_set_definition_ids output merges both types
  assert {
    condition     = length(output.policy_set_definition_ids) == 2
    error_message = "policy_set_definition_ids output should contain 2 IDs at management group scope"
  }
}