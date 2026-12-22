variable "cluster_name" {
  description = "Nom du cluster Amazon EKS"
  type        = string
}

variable "cluster_version" {
  description = "Version Kubernetes du cluster EKS"
  type        = string
  default     = "1.31"
}

variable "vpc_id" {
  description = "Identifiant du VPC cible"
  type        = string
}

variable "private_subnet_ids" {
  description = "Sous-réseaux privés pour le control plane et le node group managé"
  type        = list(string)
}

variable "enable_public_endpoint" {
  description = "Exposer l'API Kubernetes sur internet (restreint à public_access_cidrs)"
  type        = bool
  default     = false
}

variable "public_access_cidrs" {
  description = "CIDRs autorisés si enable_public_endpoint = true"
  type        = list(string)
  default     = []
}

variable "node_instance_types" {
  description = "Types d'instances EC2 du node group managé"
  type        = list(string)
  default     = ["m7i-flex.large"]
}

variable "node_min_size" {
  description = "Nombre minimal de nœuds"
  type        = number
  default     = 2
}

variable "node_desired_size" {
  description = "Nombre souhaité de nœuds"
  type        = number
  default     = 2
}

variable "node_max_size" {
  description = "Nombre maximal de nœuds"
  type        = number
  default     = 4
}

variable "api_namespace" {
  description = "Namespace Kubernetes de l'API (aligné avec melko-k8s)"
  type        = string
  default     = "melko-api"
}

variable "api_service_account" {
  description = "Nom du ServiceAccount Kubernetes lié au rôle IRSA applicatif"
  type        = string
  default     = "melko-dossiers-api"
}

