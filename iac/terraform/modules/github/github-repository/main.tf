
resource "github_repository" "this" {
  name                   = var.repository_name
  description            = var.description
  visibility             = var.visibility
  archived               = var.archived
  topics                 = var.topics
  has_issues             = var.has_issues
  has_projects           = var.has_projects
  has_wiki               = var.has_wiki
  auto_init              = var.auto_init
  has_discussions        = var.has_discussions
  delete_branch_on_merge = true
  archive_on_destroy     = false
}

# Manage vulnerability alerts via the dedicated resource (replaces deprecated github_repository.vulnerability_alerts)
resource "github_repository_vulnerability_alerts" "this" {
  count = var.archived ? 0 : 1

  repository = github_repository.this.name
  enabled    = true
}




