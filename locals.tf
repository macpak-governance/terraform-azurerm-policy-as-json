locals {
  # 1) Recursively gather files
  # Note: fileset returns empty set for non-existent folders, so validation
  # happens when file() is called on the JSON files in the policies/initiatives maps
  policy_files     = fileset(var.policy_definitions_folder, "**/*.json")
  initiative_files = fileset(var.policy_initiatives_folder, "**/*.json")

  # 2) Load JSON (keep keys stable by deriving from file path)
  policies = {
    for f in local.policy_files :
    trimsuffix(replace(f, "/", "_"), ".json") => jsondecode(file("${var.policy_definitions_folder}/${f}"))
  }

  initiatives = {
    for f in local.initiative_files :
    trimsuffix(replace(f, "/", "_"), ".json") => jsondecode(file("${var.policy_initiatives_folder}/${f}"))
  }

  # Helper: extract Azure Policy "properties" whether the file is full ARM or just the properties block
  policy_props = {
    for k, v in local.policies :
    k => (try(v.properties, v))
  }

  initiative_props = {
    for k, v in local.initiatives :
    k => (try(v.properties, v))
  }

  mg_is_set = try(trimspace(var.management_group_id), "") != ""

  # Build a map of policy names to their keys for quick lookup
  # This allows us to match initiative references to our custom policies
  policy_name_to_key = {
    for k, v in local.policy_props :
    coalesce(try(v.name, null), k) => k
  }
}
