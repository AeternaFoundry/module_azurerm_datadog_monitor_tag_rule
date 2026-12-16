variable "datadog_monitor_tag_rules" {
  description = <<EOT
Map of datadog_monitor_tag_rules, attributes below
Required:
    - datadog_monitor_id
Optional:
    - name
    - log (block):
        - aad_log_enabled (optional)
        - filter (optional, block):
            - action (required)
            - name (required)
            - value (required)
        - resource_log_enabled (optional)
        - subscription_log_enabled (optional)
    - metric (block):
        - filter (optional, block):
            - action (required)
            - name (required)
            - value (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    datadog_monitor_id = string
    name               = optional(string)
    log = optional(list(object({
      aad_log_enabled = optional(bool)
      filter = optional(list(object({
        action = string
        name   = string
        value  = string
      })))
      resource_log_enabled     = optional(bool)
      subscription_log_enabled = optional(bool)
    })))
    metric = optional(list(object({
      filter = optional(list(object({
        action = string
        name   = string
        value  = string
      })))
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.datadog_monitor_tag_rules : (
        can(regex("^(/[^/]+/[^/]+)+$", v.datadog_monitor_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.datadog_monitor_tag_rules : (
        v.log == null || alltrue([for item in v.log : (item.filter == null || alltrue([for item in item.filter : (contains(["Exclude", "Include"], item.action))]))])
      )
    ])
    error_message = "must be one of: \"Exclude\", \"Include\""
  }
  validation {
    condition = alltrue([
      for k, v in var.datadog_monitor_tag_rules : (
        v.metric == null || alltrue([for item in v.metric : (item.filter == null || alltrue([for item in item.filter : (contains(["Exclude", "Include"], item.action))]))])
      )
    ])
    error_message = "must be one of: \"Exclude\", \"Include\""
  }
}

