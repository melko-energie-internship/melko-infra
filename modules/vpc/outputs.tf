output "vpc_id" {
  description = "Identifiant du VPC"
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Identifiants des sous-réseaux privés"
  value       = module.vpc.private_subnets
}

output "public_subnet_ids" {
  description = "Identifiants des sous-réseaux publics"
  value       = module.vpc.public_subnets
}

