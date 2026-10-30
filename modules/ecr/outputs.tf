output "repository_urls" {
  description = "Mapa com as URLs dos repositórios ECR criados"
  value       = { for k, v in module.ecr : k => v.repository_url }
}

