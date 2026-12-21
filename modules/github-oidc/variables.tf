variable "role_name" {
  description = "Nom du rôle IAM assumé par GitHub Actions via OIDC"
  type        = string
}

variable "create_oidc_provider" {
  description = "Créer le fournisseur OIDC GitHub sur le compte AWS (mettre false s'il existe déjà)"
  type        = bool
  default     = true
}

variable "github_org" {
  description = "Organisation GitHub autorisée"
  type        = string
}

variable "github_repo" {
  description = "Dépôt GitHub autorisé à pousser vers ECR"
  type        = string
}

variable "github_branch" {
  description = "Branche GitHub autorisée (principe de moindre privilège)"
  type        = string
  default     = "main"
}

variable "ecr_repository_arn" {
  description = "ARN exact du dépôt ECR cible"
  type        = string
}

