variable "name" {
  description = "Name of the repository ruleset"
  type        = string
}

variable "repository" {
  description = "Name of the GitHub repository (without owner prefix)"
  type        = string
}

variable "target" {
  description = "Target type for the ruleset (branch or tag)"
  type        = string
  default     = "branch"
}

variable "enforcement" {
  description = "Enforcement state for the ruleset (active, evaluate, or disabled)"
  type        = string
  default     = "active"
}

variable "ref_name_include" {
  description = "List of ref patterns to include (e.g. [\"~DEFAULT_BRANCH\"])"
  type        = list(string)
  default     = ["~DEFAULT_BRANCH"]
}

variable "ref_name_exclude" {
  description = "List of ref patterns to exclude"
  type        = list(string)
  default     = []
}

variable "bypass_actors" {
  description = "Actors permitted to bypass this ruleset (e.g. RepositoryRole actor_id = 5 for Admin)"
  type = list(object({
    actor_id    = number
    actor_type  = string
    bypass_mode = string
  }))
  default = [
    {
      actor_id    = 5
      actor_type  = "RepositoryRole"
      bypass_mode = "always"
    }
  ]
}

variable "strict_required_status_checks_policy" {
  description = "Require pull request branches to be up to date with the target branch before merging"
  type        = bool
  default     = true
}

variable "required_status_check_contexts" {
  description = "List of required status check context names that must pass before merging"
  type        = list(string)
  default     = []
}

variable "required_code_scanning_tools" {
  description = "List of required code scanning tools and alert thresholds"
  type = list(object({
    tool                      = string
    alerts_threshold          = string
    security_alerts_threshold = string
  }))
  default = []
}

variable "can_approve_pull_request_reviews" {
  description = "Whether GitHub Actions workflows are permitted to approve pull request reviews (creates github_workflow_repository_permissions when true)"
  type        = bool
  default     = false
}

variable "default_workflow_permissions" {
  description = "Default permissions granted to the GITHUB_TOKEN when running workflows (read or write); used when can_approve_pull_request_reviews is true"
  type        = string
  default     = "read"
}
