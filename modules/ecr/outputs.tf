output "repository_arn" {
  description = "ARN du dépôt Amazon ECR"
  value       = module.ecr.repository_arn
}

output "repository_url" {
  description = "URL complète du dépôt Amazon ECR"
  value       = module.ecr.repository_url
}

