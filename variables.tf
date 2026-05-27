variable "resource_arn" {
  type        = string
  description = "ARN of the WAFv2 Web ACL to enable logging for."
  validation {
    condition     = can(regex("^arn:aws", var.resource_arn))
    error_message = "Resource ARN must be a valid AWS ARN."
  }
}

variable "log_destination_configs" {
  type        = list(string)
  description = "List of ARNs of the logging destinations (Kinesis Firehose, S3, or CloudWatch Logs)."
  validation {
    condition     = length(var.log_destination_configs) > 0
    error_message = "At least one log destination must be provided."
  }
}

variable "logging_filter" {
  type        = any
  description = "Logging filter configuration. Set to null to log all requests."
  default     = null
}

variable "redacted_fields" {
  type        = list(any)
  description = "List of fields to redact from logs."
  default     = []
}
