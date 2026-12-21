output "role_arn" {
  description = "ARN du rôle IAM à renseigner dans le secret GitHub AWS_ROLE_ARN"
  value       = module.github_oidc_role.arn
}

output "oidc_provider_arn" {
  description = "ARN du fournisseur OIDC GitHub"
  value       = try(module.oidc_provider.arn, null)
}

