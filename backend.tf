# Backend distant S3 actif pour la production (verrouillage natif sans DynamoDB, Terraform >= 1.10).
# Le nom du bucket (unique mondialement) est fourni via : terraform init -backend-config=backend.hcl
terraform {
  backend "s3" {
    key          = "prod/melko-infra/terraform.tfstate"
    region       = "eu-west-3"
    encrypt      = true
    use_lockfile = true
  }
}
