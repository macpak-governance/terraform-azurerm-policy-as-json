# Nested Structure Example

This example demonstrates how to use the Azure Policy Library module with nested folder structures for better organization.

## Structure

```
examples/nested/
├── policies/
│   ├── security/
│   │   └── enforce-https.json        # Storage HTTPS enforcement policy
│   └── compute/
│       └── allowed-vm-sizes.json     # VM size restriction policy
├── initiatives/
│   ├── security/
│   │   └── storage-security.json     # Storage security initiative
│   └── compute/
│       └── vm-governance.json        # VM governance initiative
├── main.tf                           # Module configuration
├── outputs.tf                        # Output definitions
└── README.md                         # This file
```

## Features Demonstrated

1. **Nested Folder Organization**: Policies and initiatives are organized in category-specific subfolders
2. **Policy Definition Groups**: Both initiatives include `policyDefinitionGroups` for better organization
3. **Cross-Category Policies**: Shows how to structure different policy categories (Security, Compute)
4. **Parameter Management**: Demonstrates parameter passing between initiatives and policies

## Key Naming Convention

The module automatically transforms nested folder paths into resource keys:
- `policies/security/enforce-https.json` becomes `security_enforce-https`
- `policies/compute/allowed-vm-sizes.json` becomes `compute_allowed-vm-sizes`
- `initiatives/security/storage-security.json` becomes `security_storage-security`
- `initiatives/compute/vm-governance.json` becomes `compute_vm-governance`

## Usage

```bash
# Initialize Terraform
terraform init

# Plan the deployment
terraform plan

# Apply the configuration
terraform apply
```

## Expected Resources

This example will create:
- 2 policy definitions (one security, one compute)
- 2 policy set definitions/initiatives (one security, one compute)
- Each initiative includes policy definition groups for better organization
<!-- BEGIN_TF_DOCS -->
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

No inputs.

## Outputs

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_compute_policies"></a> [compute\_policies](#output\_compute\_policies) | Compute policy definitions created from nested structure |
| <a name="output_management_group_policy_set_definitions"></a> [management\_group\_policy\_set\_definitions](#output\_management\_group\_policy\_set\_definitions) | Map of created Azure management group policy set definitions (initiatives) |
| <a name="output_policy_definition_ids"></a> [policy\_definition\_ids](#output\_policy\_definition\_ids) | Map of policy definition names to their resource IDs |
| <a name="output_policy_definitions"></a> [policy\_definitions](#output\_policy\_definitions) | Map of created Azure policy definitions |
| <a name="output_policy_set_definition_ids"></a> [policy\_set\_definition\_ids](#output\_policy\_set\_definition\_ids) | Map of policy set definition names to their resource IDs |
| <a name="output_policy_set_definitions"></a> [policy\_set\_definitions](#output\_policy\_set\_definitions) | Map of created Azure policy set definitions (initiatives) |
| <a name="output_security_policies"></a> [security\_policies](#output\_security\_policies) | Security policy definitions created from nested structure |
<!-- END_TF_DOCS -->