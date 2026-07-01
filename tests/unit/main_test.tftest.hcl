# Unit Tests for tf-atom-wafv2-web-acl-logging-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Run with:         terraform test -test-directory=tests/unit
# Run verbose:      terraform test -test-directory=tests/unit -verbose
# Run specific:     terraform test -test-directory=tests/unit -run "creates_when_enabled"
#
# Assertions target PLAN-KNOWN values only (tf-label id, resource count,
# input pass-throughs, the enabled flag). Computed attributes such as the
# logging configuration `id`/`arn` are unknown under a mock provider and are
# therefore NOT asserted on.

mock_provider "aws" {}

variables {
  # tf-label (context.tf) identity
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # Module-required inputs
  resource_arn = "arn:aws:wafv2:us-east-1:123456789012:regional/webacl/eg-test-thing/12345678-1234-1234-1234-123456789012"
  log_destination_configs = [
    "arn:aws:firehose:us-east-1:123456789012:deliverystream/aws-waf-logs-eg-test-thing",
  ]
}

# ---------------------------------------------------------------------------
# Test: module creates the logging configuration when enabled (default)
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "Module should report enabled == true by default."
  }

  assert {
    condition     = module.this.id == "eg-test-thing"
    error_message = "tf-label id should be 'eg-test-thing' for namespace=eg, stage=test, name=thing."
  }

  assert {
    condition     = length(aws_wafv2_web_acl_logging_configuration.this) == 1
    error_message = "Exactly one logging configuration resource should be planned when enabled."
  }
}

# ---------------------------------------------------------------------------
# Test: module creates nothing when disabled
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = output.enabled == false
    error_message = "Module should report enabled == false when disabled."
  }

  assert {
    condition     = length(aws_wafv2_web_acl_logging_configuration.this) == 0
    error_message = "No logging configuration resource should be planned when disabled."
  }

  assert {
    condition     = output.logging_configuration_id == ""
    error_message = "logging_configuration_id should be empty when the module is disabled."
  }
}
