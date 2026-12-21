variable "repository_name" {
  description = "Nom du dépôt Amazon ECR"
  type        = string
}

variable "force_delete" {
  description = "Autoriser la suppression du dépôt même s'il contient des images"
  type        = bool
  default     = false
}

