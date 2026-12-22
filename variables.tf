variable "aws_region" {
  description = "Région AWS cible"
  type        = string
  default     = "eu-west-3"
}

variable "project_name" {
  description = "Nom du projet utilisé pour préfixer les ressources"
  type        = string
  default     = "melko"
}

variable "environment" {
  description = "Environnement cible (dev, staging, prod)"
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  description = "Plage CIDR du VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "2 zones de disponibilité AWS"
  type        = list(string)
  default     = ["eu-west-3a", "eu-west-3b"]
}

variable "private_subnets" {
  description = "Sous-réseaux privés (EKS Control Plane & Node Groups)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "public_subnets" {
  description = "Sous-réseaux publics (NAT Gateway & futurs ALB)"
  type        = list(string)
  default     = ["10.0.101.0/24", "10.0.102.0/24"]
}

variable "single_nat_gateway" {
  description = "Une seule NAT Gateway pour maîtriser les coûts (false en haute disponibilité multi-AZ)"
  type        = bool
  default     = true
}

variable "ecr_repository_name" {
  description = "Nom du dépôt ECR (aligné avec melko-dossiers-api et melko-k8s)"
  type        = string
  default     = "melko-dossiers-api"
}

variable "eks_cluster_version" {
  description = "Version Kubernetes du cluster EKS"
  type        = string
  default     = "1.31"
}

variable "eks_enable_public_endpoint" {
  description = "Exposer l'API Kubernetes publiquement (restreint à eks_public_access_cidrs)"
  type        = bool
  default     = false
}

variable "eks_public_access_cidrs" {
  description = "CIDRs autorisés si eks_enable_public_endpoint = true"
  type        = list(string)
  default     = []
}

variable "eks_node_instance_types" {
  description = "Types d'instances EC2 du node group managé"
  type        = list(string)
  default     = ["m7i-flex.large"]
}

variable "eks_node_min_size" {
  description = "Taille minimale du node group EKS"
  type        = number
  default     = 2
}

variable "eks_node_desired_size" {
  description = "Taille désirée du node group EKS"
  type        = number
  default     = 2
}

variable "eks_node_max_size" {
  description = "Taille maximale du node group EKS"
  type        = number
  default     = 4
}

variable "github_org" {
  description = "Organisation GitHub autorisée via OIDC"
  type        = string
  default     = "melko-energie-internship"
}

variable "github_app_repo" {
  description = "Nom du dépôt applicatif autorisé à pousser vers ECR"
  type        = string
  default     = "melko-dossiers-api"
}

variable "create_github_oidc_provider" {
  description = "Créer le fournisseur OIDC GitHub sur le compte AWS"
  type        = bool
  default     = true
}

