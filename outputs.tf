output "logging_configuration_id" {
  description = "The ID of the WAFv2 Web ACL Logging Configuration."
  value       = try(aws_wafv2_web_acl_logging_configuration.this[0].id, "")
}

output "enabled" {
  description = "Whether the module is enabled."
  value       = local.enabled
}
