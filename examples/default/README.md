<!-- BEGIN_TF_DOCS -->
# Default Example

This example demonstrates the basic usage of the Azure Policy Library module with minimal configuration.

## Features

- Defines a custom policy for tag enforcement
- Creates an initiative that references both custom and built-in policies
- Demonstrates automatic custom policy ID resolution
- Deploys to subscription scope

## Custom Policy Resolution

This example demonstrates a key feature: **initiatives can reference custom policies by name**.

In `initiatives/tag-governance.json`, the initiative references:

1. **Custom policy** (`require-tag-example`): The module automatically resolves this to the actual Azure resource ID
2. **Built-in policy** (`1e30110a-5ceb-460c-a204-c1c3969c6d62`): Passed through unchanged

```json
"policyDefinitions": [
  {
    "policyDefinitionId": "/providers/Microsoft.Authorization/policyDefinitions/require-tag-example",
    "policyDefinitionReferenceId": "CustomRequireTag"
  },
  {
    "policyDefinitionId": "/providers/Microsoft.Authorization/policyDefinitions/1e30110a-5ceb-460c-a204-c1c3969c6d62",
    "policyDefinitionReferenceId": "BuiltInRequireTagValue"
  }
]
```

This resolution also ensures proper destroy ordering - the initiative is deleted before the custom policy it references.

## Prerequisites

- Azure CLI logged in or Service Principal configured
- Terraform >= 1.7
- Subscription-level permissions for policy management
- Azure subscription ID (set via `ARM_SUBSCRIPTION_ID` environment variable or `subscription_id` variable)

## Usage

```bash
# Set your Azure subscription ID
export ARM_SUBSCRIPTION_ID="your-subscription-id"

# Initialize and plan
terraform init
terraform plan

# Apply changes
terraform apply
```

## Requirements

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.7 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 3.71, < 5.0 |

## Providers

## Providers

No providers.

## Modules

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_policy_library"></a> [policy\_library](#module\_policy\_library) | ../.. | n/a |

## Resources

## Resources

No resources.

## Inputs

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_subscription_id"></a> [subscription\_id](#input\_subscription\_id) | The Azure subscription ID where policies will be deployed. Can be set via ARM\_SUBSCRIPTION\_ID environment variable. | `string` | `null` | no |

## Outputs

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_management_group_policy_set_definitions"></a> [management\_group\_policy\_set\_definitions](#output\_management\_group\_policy\_set\_definitions) | Map of created Azure management group policy set definitions (initiatives) |
| <a name="output_policy_definition_ids"></a> [policy\_definition\_ids](#output\_policy\_definition\_ids) | Map of policy definition names to their resource IDs |
| <a name="output_policy_definitions"></a> [policy\_definitions](#output\_policy\_definitions) | Map of created Azure policy definitions |
| <a name="output_policy_set_definition_ids"></a> [policy\_set\_definition\_ids](#output\_policy\_set\_definition\_ids) | Map of policy set definition names to their resource IDs |
| <a name="output_policy_set_definitions"></a> [policy\_set\_definitions](#output\_policy\_set\_definitions) | Map of created Azure policy set definitions (initiatives) |

## Next Steps

After deploying this example:

1. Review the created policy definition in the Azure Portal
2. Check the policy assignment scope and parameters
3. Test the policy by creating resources with and without the required tag
4. Consider enabling enforcement mode (`enforce = true`) after testing

## Cleanup

To clean up the resources created by this example:

```bash
export ARM_SUBSCRIPTION_ID="your-subscription-id"
terraform destroy
```

## Additional Examples

For more advanced scenarios, check out the other examples in the `examples/` directory.
<!-- END_TF_DOCS -->