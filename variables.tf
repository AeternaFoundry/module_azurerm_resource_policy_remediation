variable "resource_policy_remediations" {
  description = <<EOT
Map of resource_policy_remediations, attributes below
Required:
    - name
    - policy_assignment_id
    - resource_id
Optional:
    - failure_percentage
    - location_filters
    - parallel_deployments
    - policy_definition_reference_id
    - resource_count
    - resource_discovery_mode
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name                           = string
    policy_assignment_id           = string
    resource_id                    = string
    failure_percentage             = optional(number)
    location_filters               = optional(list(string))
    parallel_deployments           = optional(number)
    policy_definition_reference_id = optional(string)
    resource_count                 = optional(number)
    resource_discovery_mode        = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.resource_policy_remediations : (
        (length(v.name) >= 1 && length(v.name) <= 260) && (!strcontains(v.name, "%") && !strcontains(v.name, "^") && !strcontains(v.name, "#") && !strcontains(v.name, "/") && !strcontains(v.name, "\\") && !strcontains(v.name, "&") && !strcontains(v.name, "?")) && (!can(regex("[A-Z]", v.name)))
      )
    ])
    error_message = "all of: must be between 1 and 260 characters; must not contain any of: %^#/\\&?; cannot contain upper case letters"
  }
  validation {
    condition = alltrue([
      for k, v in var.resource_policy_remediations : (
        can(regex("^(/[^/]+/[^/]+)+$", v.resource_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.resource_policy_remediations : (
        v.failure_percentage == null || (v.failure_percentage >= 0 && v.failure_percentage <= 1.0)
      )
    ])
    error_message = "must be between 0 and 1.0"
  }
  validation {
    condition = alltrue([
      for k, v in var.resource_policy_remediations : (
        v.parallel_deployments == null || (v.parallel_deployments > 0)
      )
    ])
    error_message = "must be positive"
  }
  validation {
    condition = alltrue([
      for k, v in var.resource_policy_remediations : (
        v.resource_count == null || (v.resource_count > 0)
      )
    ])
    error_message = "must be positive"
  }
  validation {
    condition = alltrue([
      for k, v in var.resource_policy_remediations : (
        v.location_filters == null || (alltrue([for x in v.location_filters : length(trimspace(x)) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.resource_policy_remediations : (
        v.resource_discovery_mode == null || (contains(["ExistingNonCompliant", "ReEvaluateCompliance"], v.resource_discovery_mode))
      )
    ])
    error_message = "must be one of: \"ExistingNonCompliant\", \"ReEvaluateCompliance\""
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

