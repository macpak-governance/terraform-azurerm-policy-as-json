variable "policy_definitions_folder" {
  type        = string
  description = "Path to the folder containing Azure policy definition JSON files (e.g., 'policy/policies')"
}

variable "policy_initiatives_folder" {
  type        = string
  description = "Path to the folder containing Azure policy initiative (policy set) definition JSON files (e.g., 'policy/initiatives')"
}

variable "management_group_id" {
  type        = string
  default     = ""
  description = "Azure Management Group ID where policy set definitions should be created. Leave empty to create at subscription scope."

  validation {
    condition     = can(regex("^$|^/providers/Microsoft\\.Management/managementGroups/[a-zA-Z0-9._-]+$", var.management_group_id))
    error_message = "Management group ID must be empty or contain only alphanumeric characters, periods, underscores, and hyphens."
  }
}

