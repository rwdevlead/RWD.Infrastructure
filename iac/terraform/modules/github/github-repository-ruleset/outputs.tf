output "ruleset_id" {
  description = "Numeric ID of the repository ruleset"
  value       = github_repository_ruleset.this.ruleset_id
}

output "id" {
  description = "Terraform resource ID of the repository ruleset"
  value       = github_repository_ruleset.this.id
}
