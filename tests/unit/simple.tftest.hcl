# Simple validation tests for Azure Policy Library module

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
  management_group_id       = ""
}

# Test basic module validation
run "test_module_validation" {
  command = plan

  # This test will fail if there are syntax errors in the module
  # The plan will validate the configuration without requiring Azure auth
}