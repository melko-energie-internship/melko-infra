variable "name" {
  description = "Nom du VPC et préfixe des ressources réseau"
  type        = string
}

variable "cidr" {
  description = "Plage CIDR principale du VPC"
  type        = string
}

variable "azs" {
  description = "Liste des zones de disponibilité AWS (2 AZs)"
  type        = list(string)
}

variable "private_subnets" {
  description = "CIDRs des sous-réseaux privés (nœuds EKS)"
  type        = list(string)
}

variable "public_subnets" {
  description = "CIDRs des sous-réseaux publics (NAT Gateway / ALB)"
  type        = list(string)
}

variable "single_nat_gateway" {
  description = "Utiliser une seule NAT Gateway pour réduire les coûts hors HA stricte"
  type        = bool
  default     = true
}

