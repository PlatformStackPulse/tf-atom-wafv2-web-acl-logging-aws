resource "aws_wafv2_web_acl_logging_configuration" "this" {
  count = local.enabled ? 1 : 0

  log_destination_configs = var.log_destination_configs
  resource_arn            = var.resource_arn

  dynamic "logging_filter" {
    for_each = var.logging_filter != null ? [var.logging_filter] : []
    content {
      default_behavior = logging_filter.value.default_behavior

      dynamic "filter" {
        for_each = lookup(logging_filter.value, "filters", [])
        content {
          behavior    = filter.value.behavior
          requirement = filter.value.requirement

          dynamic "condition" {
            for_each = lookup(filter.value, "conditions", [])
            content {
              dynamic "action_condition" {
                for_each = lookup(condition.value, "action", null) != null ? [condition.value.action] : []
                content {
                  action = action_condition.value
                }
              }
            }
          }
        }
      }
    }
  }

  dynamic "redacted_fields" {
    for_each = var.redacted_fields
    content {
      dynamic "single_header" {
        for_each = lookup(redacted_fields.value, "single_header", null) != null ? [redacted_fields.value.single_header] : []
        content {
          name = single_header.value
        }
      }
    }
  }
}
