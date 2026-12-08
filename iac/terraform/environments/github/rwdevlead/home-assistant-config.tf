module "home_assistant_config" {
  source = "../../../modules/github/github-repository"

  repository_name = "home-assistant-config"
  description     = "Home Assistant configuration - ${local.managed_by}"
  visibility      = "private"

  topics          = ["home-assistant"]
  has_issues      = local.repo_features.has_issues
  has_projects    = local.repo_features.has_projects
  has_wiki        = local.repo_features.has_wiki
  auto_init       = false
  has_discussions = local.repo_features.has_discussions
}
