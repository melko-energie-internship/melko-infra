output "cluster_name" {
  description = "Nom du cluster EKS"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "Endpoint de l'API Kubernetes EKS"
  value       = module.eks.cluster_endpoint
}

output "oidc_provider_arn" {
  description = "ARN du provider OIDC EKS (IRSA)"
  value       = module.eks.oidc_provider_arn
}

output "api_irsa_role_arn" {
  description = "ARN du rôle IRSA lié à melko-api:melko-dossiers-api"
  value       = aws_iam_role.api_irsa.arn
}

output "alb_controller_irsa_role_arn" {
  description = "ARN du rôle IRSA pour l'AWS Load Balancer Controller"
  value       = module.alb_controller_irsa.iam_role_arn
}

