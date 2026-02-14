# terraform-azurerm-policy-as-json

[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Terraform](https://img.shields.io/badge/terraform-%23623CE4.svg?style=flat&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Azure](https://img.shields.io/badge/azure-%230072C6.svg?style=flat&logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/)

A Terraform module for managing Azure Policy definitions and initiatives using **pure JSON files** - no HCL wrapper code needed per policy.

## Why This Module?

| Feature | This Module | gettek/policy-as-code | EPAC |
|---------|-------------|----------------------|------|
| Policy definition format | Pure JSON | JSON + HCL per policy | JSON |
| Add a new policy | Drop JSON file | Add JSON + write HCL module block | Add JSON + configure pipeline |
| Terraform-native | Yes | Yes | No (PowerShell) |
| Learning curve | Low | Medium | High |

**Key advantage**: Drop JSON files in folders, run `terraform apply`. No HCL boilerplate per policy.

## Quick Start

```hcl
module "azure_policy" {
  source  = "macpak-governance/policy-as-json/azurerm"
  version = "~> 0.1"

  policy_definitions_folder = "./policies"
  policy_initiatives_folder = "./initiatives"
}
```

That's it. All JSON files in those folders are automatically deployed.

## Features

- **File-based Policy Management**: Deploy policies from JSON files organized in folders
- **Auto-discovery**: Recursively finds all `*.json` files in policy folders
- **Policy Set Definitions**: Create policy initiatives from JSON definitions
- **Dual Scope Support**: Deploy to subscription or management group scope
- **ARM Template Compatibility**: Supports both standalone JSON and ARM template formats
- **Built-in to Custom Resolution**: Initiatives can reference both built-in and custom policies

## Known Limitations

### Empty or Non-Existent Folders

If a folder path doesn't exist or contains no JSON files, the module will simply create zero resources for that type - no error is raised. This is intentional behavior that allows:

- Starting with policies only (empty initiatives folder)
- Starting with initiatives only (empty policies folder)
- Gradual migration by adding files incrementally

### Policy Deletion Requires Two-Step Apply

Due to a [Terraform core limitation](https://github.com/hashicorp/terraform/issues/32136), removing a policy that's referenced by an initiative requires a two-step process:

**The Problem**: When you delete both a policy JSON file and its reference in an initiative JSON, Terraform may try to delete the policy before updating the initiative. Azure blocks this because the policy is still referenced.

**The Workaround**:

```bash
# Step 1: Remove the policy reference from the initiative JSON only
# (keep the policy JSON file)
terraform apply

# Step 2: Now delete the policy JSON file
terraform apply
```

**Why this happens**: Terraform builds its dependency graph from the desired state, not current state. When a policy is removed from configuration, Terraform loses visibility of the dependency.

**Note**: This limitation affects ALL Terraform-based Azure Policy modules (including gettek/policy-as-code). It's not specific to this module. The only tool that handles this correctly is [EPAC](https://azure.github.io/enterprise-azure-policy-as-code/) (PowerShell-based).

## Usage

### Directory Structure

```
your-project/
├── main.tf
├── policies/
│   ├── security/
│   │   └── require-https.json
│   └── tagging/
│       └── require-environment-tag.json
└── initiatives/
    └── security-baseline.json
```

### Basic Configuration

```hcl
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.71, < 5.0"
    }
  }
}

provider "azurerm" {
  features {}
}

module "azure_policy" {
  source  = "macpak-governance/policy-as-json/azurerm"
  version = "~> 0.1"

  policy_definitions_folder = "./policies"
  policy_initiatives_folder = "./initiatives"
}
```

### Management Group Scope

```hcl
module "azure_policy" {
  source  = "macpak-governance/policy-as-json/azurerm"
  version = "~> 0.1"

  policy_definitions_folder = "./policies"
  policy_initiatives_folder = "./initiatives"
  management_group_id       = "/providers/Microsoft.Management/managementGroups/my-mg"
}
```

### Policy Definition JSON Format

```json
{
  "name": "require-https-storage",
  "displayName": "Require HTTPS for Storage Accounts",
  "description": "Ensures storage accounts only accept HTTPS traffic",
  "policyType": "Custom",
  "mode": "Indexed",
  "policyRule": {
    "if": {
      "allOf": [
        {
          "field": "type",
          "equals": "Microsoft.Storage/storageAccounts"
        },
        {
          "field": "Microsoft.Storage/storageAccounts/supportsHttpsTrafficOnly",
          "notEquals": "true"
        }
      ]
    },
    "then": {
      "effect": "deny"
    }
  },
  "parameters": {},
  "metadata": {
    "category": "Storage",
    "version": "1.0.0"
  }
}
```

### Initiative JSON Format

Initiatives can reference both **custom policies** (created by this module) and **built-in policies**:

```json
{
  "name": "security-baseline",
  "displayName": "Security Baseline Initiative",
  "description": "Core security policies",
  "policyType": "Custom",
  "policyDefinitions": [
    {
      "policyDefinitionId": "/providers/Microsoft.Authorization/policyDefinitions/require-https-storage",
      "policyDefinitionReferenceId": "RequireHttpsStorage"
    },
    {
      "policyDefinitionId": "/providers/Microsoft.Authorization/policyDefinitions/404c3081-a854-4457-ae30-26a93ef643f9",
      "policyDefinitionReferenceId": "SecureTransferToStorage"
    }
  ],
  "metadata": {
    "category": "Security"
  }
}
```

The module automatically resolves custom policy references to the actual resource IDs.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.7 |
| azurerm | >= 3.71, < 5.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| policy_definitions_folder | Path to folder containing policy definition JSON files. Empty/non-existent folder = no policies created. | `string` | n/a | yes |
| policy_initiatives_folder | Path to folder containing initiative JSON files. Empty/non-existent folder = no initiatives created. | `string` | n/a | yes |
| management_group_id | Management group ID for scope. Empty = subscription scope | `string` | `""` | no |

## Outputs

| Name | Description |
|------|-------------|
| policy_definitions | Map of created policy definitions |
| policy_set_definitions | Map of created policy set definitions (initiatives) |
| policy_definition_ids | Map of policy names to resource IDs |
| policy_set_definition_ids | Map of initiative names to resource IDs |

## Examples

See the [examples](./examples/) directory:

- [default](./examples/default/) - Basic subscription scope deployment
- [nested](./examples/nested/) - Nested folder structure

## Testing

```bash
# Run unit tests
terraform test -test-directory=tests/unit

# Format check
terraform fmt -check -recursive

# Validate
terraform validate
```

## Contributing

Contributions welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Run tests before submitting
4. Submit a pull request

## License

MIT License - see [LICENSE](LICENSE) for details.

## Related Projects

- [gettek/policy-as-code](https://registry.terraform.io/modules/gettek/policy-as-code/azurerm) - Alternative with HCL per policy
- [EPAC](https://azure.github.io/enterprise-azure-policy-as-code/) - Microsoft's PowerShell-based solution
- [Azure Landing Zones](https://registry.terraform.io/modules/Azure/caf-enterprise-scale/azurerm) - Full landing zone with policies
