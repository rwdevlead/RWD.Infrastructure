terraform {
  required_providers {
    github = {
      source  = "integrations/github"
      version = ">= 6.9.0"
    }
  }
}

resource "github_repository_ruleset" "this" {
  name        = var.name
  repository  = var.repository
  target      = var.target
  enforcement = var.enforcement

  # Keep admin/role bypasses explicit because rulesets do not inherit classic branch protection's enforce_admins setting
  dynamic "bypass_actors" {
    for_each = var.bypass_actors
    content {
      actor_id    = bypass_actors.value.actor_id
      actor_type  = bypass_actors.value.actor_type
      bypass_mode = bypass_actors.value.bypass_mode
    }
  }

  conditions {
    ref_name {
      include = var.ref_name_include
      exclude = var.ref_name_exclude
    }
  }

  rules {
    dynamic "required_status_checks" {
      for_each = length(var.required_status_check_contexts) > 0 ? [1] : []
      content {
        strict_required_status_checks_policy = var.strict_required_status_checks_policy

        dynamic "required_check" {
          for_each = var.required_status_check_contexts
          content {
            context = required_check.value
          }
        }
      }
    }

    dynamic "required_code_scanning" {
      for_each = length(var.required_code_scanning_tools) > 0 ? [1] : []
      content {
        dynamic "required_code_scanning_tool" {
          for_each = var.required_code_scanning_tools
          content {
            tool                      = required_code_scanning_tool.value.tool
            alerts_threshold          = required_code_scanning_tool.value.alerts_threshold
            security_alerts_threshold = required_code_scanning_tool.value.security_alerts_threshold
          }
        }
      }
    }
  }
}

resource "github_workflow_repository_permissions" "this" {
  count = var.can_approve_pull_request_reviews ? 1 : 0

  repository                       = var.repository
  default_workflow_permissions     = var.default_workflow_permissions
  can_approve_pull_request_reviews = var.can_approve_pull_request_reviews
}
