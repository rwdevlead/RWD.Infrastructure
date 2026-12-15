# GitHub Repository Ruleset Module

This module manages additive `github_repository_ruleset` rules for a GitHub repository—specifically required CI status checks and CodeQL code-scanning alert gating—with explicit admin bypass support.

## Features

- Targets `~DEFAULT_BRANCH` (or custom ref patterns) with `active`, `evaluate`, or `disabled` enforcement
- Enforces required CI status checks with strict up-to-date branch verification
- Enforces CodeQL (`required_code_scanning`) alert and security severity thresholds
- Preserves Repository Admin bypass (`actor_id = 5`, `actor_type = "RepositoryRole"`, `bypass_mode = "always"`) by default

## Usage

```hcl
module "ruleset_example" {
  source = "../../../modules/github/github-repository-ruleset"

  name       = "ci-and-codeql-protection"
  repository = module.example_repo.repository_name

  required_status_check_contexts = [
    "Backend (.NET 10)",
    "Frontend (React + Vite)",
    "Docker Build Check",
  ]

  required_code_scanning_tools = [
    {
      tool                      = "CodeQL"
      alerts_threshold          = "errors"
      security_alerts_threshold = "high_or_higher"
    }
  ]
}
```

## Notes

- Requires `integrations/github` provider `>= 6.9.0`.
- Repository Rulesets do not inherit classic `github_branch_protection` settings such as `enforce_admins = false`; keep `bypass_actors` configured if admins should retain bypass capability.
- When used alongside `github-branch-protection`, omit overlapping PR review/deletion rules from the ruleset so both resources remain non-contradictory.

## Inputs

| Name                                 | Description                                                         | Type           | Default                   | Required |
| ------------------------------------ | ------------------------------------------------------------------- | -------------- | ------------------------- | -------- |
| name                                 | Name of the repository ruleset                                      | `string`       | n/a                       | yes      |
| repository                           | Name of the GitHub repository (without owner prefix)                | `string`       | n/a                       | yes      |
| target                               | Target type for the ruleset (`branch` or `tag`)                     | `string`       | `"branch"`                | no       |
| enforcement                          | Enforcement state (`active`, `evaluate`, or `disabled`)             | `string`       | `"active"`                | no       |
| ref_name_include                     | List of ref patterns to include                                     | `list(string)` | `["~DEFAULT_BRANCH"]`     | no       |
| ref_name_exclude                     | List of ref patterns to exclude                                     | `list(string)` | `[]`                      | no       |
| bypass_actors                        | Actors permitted to bypass this ruleset                             | `list(object)` | Admin `RepositoryRole`    | no       |
| strict_required_status_checks_policy | Require branches to be up to date before merging                    | `bool`         | `true`                    | no       |
| required_status_check_contexts       | List of required status check context names                         | `list(string)` | `[]`                      | no       |
| required_code_scanning_tools         | List of required code scanning tools and alert thresholds           | `list(object)` | `[]`                      | no       |
| can_approve_pull_request_reviews     | Allow GitHub Actions to approve PR reviews (creates resource)       | `bool`         | `false`                   | no       |
| default_workflow_permissions         | Default `GITHUB_TOKEN` workflow permissions (`read` or `write`)     | `string`       | `"read"`                  | no       |

## Outputs

| Name       | Description                                    |
| ---------- | ---------------------------------------------- |
| ruleset_id | Numeric ID of the repository ruleset           |
| id         | Terraform resource ID of the repository ruleset |
