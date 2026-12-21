# Exemple de backend distant S3 avec verrouillage natif sans DynamoDB (Terraform >= 1.10).
# Décommenter le bloc ci-dessous puis exécuter : terraform init -backend-config=backend.hcl
#
# terraform {
#   backend "s3" {
#     bucket       = "melko-energie-terraform-state"
#     key          = "prod/melko-infra/terraform.tfstate"
#     region       = "eu-west-3"
#     encrypt      = true
#     use_lockfile = true
#   }
# }

