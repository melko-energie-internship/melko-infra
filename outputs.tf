output "vpc_id" {
  description = "Identifiant du VPC provisionné"
  value       = module.vpc.vpc_id
}

output "ecr_repository_url" {
  description = "URL ECR à utiliser dans melko-k8s (overlays/eks) et le workflow CD"
  value       = module.ecr.repository_url
}

output "eks_cluster_name" {
  description = "Nom du cluster EKS pour aws eks update-kubeconfig"
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "Endpoint privé/contrôlé du cluster EKS"
  value       = module.eks.cluster_endpoint
}

output "eks_api_irsa_role_arn" {
  description = "ARN du rôle IRSA lié au ServiceAccount melko-api:melko-dossiers-api"
  value       = module.eks.api_irsa_role_arn
}

output "eks_alb_controller_irsa_role_arn" {
  description = "ARN du rôle IRSA pour l'AWS Load Balancer Controller"
  value       = module.eks.alb_controller_irsa_role_arn
}

output "github_actions_ecr_role_arn" {
  description = "ARN du rôle OIDC à configurer dans le secret AWS_ROLE_ARN de melko-dossiers-api"
  value       = module.github_oidc.role_arn
}

