# Melko Infrastructure (`melko-infra`)

[![Terraform Validate & Security Scan](https://github.com/melko-energie-internship/melko-infra/actions/workflows/terraform.yml/badge.svg)](https://github.com/melko-energie-internship/melko-infra/actions/workflows/terraform.yml)

Infrastructure AWS modulaire en **Terraform** pour héberger l'API `melko-dossiers-api` sur **Amazon EKS** avec registre **Amazon ECR**, réseau isolé (**VPC** multi-AZ) et authentification **OIDC / IRSA** sans secrets statiques.

Ce dépôt fait partie de la plateforme [`melko-energie-internship`](https://github.com/melko-energie-internship) *(voir le [README global de l'organisation](https://github.com/melko-energie-internship))* :

| Dépôt | Rôle | Lien |
| :--- | :--- | :--- |
| **`melko-dossiers-api`** | API FastAPI, console web `/`, tests `pytest`, `Dockerfile` non-root, CI/CD | [`melko-energie-internship/melko-dossiers-api`](https://github.com/melko-energie-internship/melko-dossiers-api) |
| **`melko-k8s`** | Manifestes Kubernetes Kustomize (`base`, `kind`, `eks`) | [`melko-energie-internship/melko-k8s`](https://github.com/melko-energie-internship/melko-k8s) |
| **`melko-infra`** | Infrastructure AWS en Terraform (VPC, ECR, EKS, IRSA, OIDC) | *(ce dépôt)* |

---

## Architecture AWS & DevSecOps

![Architecture Cloud, Kubernetes et DevSecOps — Melko Énergie](docs/melko-platform-architecture.png)

---

## Architecture & Wrapped Modules

L'infrastructure s'appuie sur des **wrapped modules** locaux (`modules/*`) qui encapsulent les modules officiels `terraform-aws-modules` afin d'imposer des garde-fous sécurité par défaut :

| Module local | Module encapsulé | Ressources & durcissement |
| :--- | :--- | :--- |
| `modules/vpc` | `terraform-aws-modules/vpc/aws` | VPC `10.0.0.0/16` sur 2 AZs (`eu-west-3a/b`), 2 subnets publics, 2 subnets privés, NAT Gateway, IGW, VPC Flow Logs, default SG verrouillé |
| `modules/ecr` | `terraform-aws-modules/ecr/aws` | Dépôt `melko-dossiers-api`, `scan_on_push = true`, tags `IMMUTABLE`, chiffrement KMS, lifecycle policy (15 images max, untagged 7j) |
| `modules/eks` | `terraform-aws-modules/eks/aws` | Cluster EKS `1.31` en subnets privés, secrets chiffrés KMS, logs control plane, node group managé (`m7i-flex.large`, IMDSv2, EBS chiffré), **IRSA** activé |
| `modules/github-oidc` | `terraform-aws-modules/iam/aws` | Provider OIDC GitHub + rôle IAM **least privilege** limité à `main` de `melko-dossiers-api` sur l'ARN du dépôt ECR |

### IRSA (IAM Roles for Service Accounts)
Le module `modules/eks` active `enable_irsa = true` et provisionne deux rôles IAM liés aux ServiceAccounts Kubernetes :
- **`api_irsa`** : restreint à `system:serviceaccount:melko-api:melko-dossiers-api` (prêt pour accéder à RDS/Secrets Manager/S3 sans clé statique).
- **`alb_controller_irsa`** : restreint à `kube-system:aws-load-balancer-controller` pour l'**AWS Load Balancer Controller** (Ingress ALB).

---

## Prérequis & Déploiement

### Prérequis
- **Terraform >= 1.10.0** (pour le verrouillage natif S3 `use_lockfile = true`).
- **AWS CLI v2** configuré avec des permissions de provisioning IAM/VPC/ECR/EKS.

### 1. Prérequis : créer le bucket S3 de state (une seule fois en production)

En production, l'état Terraform (`terraform.tfstate`) **ne doit jamais rester en local** : [`backend.tf`](backend.tf) active le backend distant **Amazon S3** avec chiffrement (`encrypt = true`) et verrouillage natif sans DynamoDB (`use_lockfile = true`).

```bash
# Créer un bucket S3 chiffré, versionné et privé (remplacer <ACCOUNT_ID>)
export TF_STATE_BUCKET="melko-energie-tfstate-<ACCOUNT_ID>"

aws s3api create-bucket \
  --bucket "$TF_STATE_BUCKET" \
  --region eu-west-3 \
  --create-bucket-configuration LocationConstraint=eu-west-3

aws s3api put-bucket-versioning \
  --bucket "$TF_STATE_BUCKET" \
  --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption \
  --bucket "$TF_STATE_BUCKET" \
  --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

aws s3api put-public-access-block \
  --bucket "$TF_STATE_BUCKET" \
  --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
```

### 2. Commandes Terraform

```bash
# 1. Configurer les variables et le nom du bucket de state
cp terraform.tfvars.example terraform.tfvars
cp backend.hcl.example backend.hcl

# 2. Initialiser Terraform avec le backend distant S3 (use_lockfile = true)
terraform init -backend-config=backend.hcl

# 3. Vérifier le plan d'exécution
terraform plan -out=tfplan

# 4. Provisionner l'infrastructure
terraform apply tfplan
```

### Connecter les 3 dépôts après `terraform apply`

```bash
# Récupérer les valeurs de sortie
terraform output -raw github_actions_ecr_role_arn   # -> Secret AWS_ROLE_ARN dans melko-dossiers-api
terraform output -raw ecr_repository_url            # -> Image ECR dans melko-k8s/overlays/eks
terraform output -raw eks_cluster_name              # -> aws eks update-kubeconfig --region eu-west-3 --name ...
```

---

## Validation CI/CD (GitHub Actions)

Le workflow [`.github/workflows/terraform.yml`](.github/workflows/terraform.yml) (avec toutes les actions épinglées par commit SHA) exécute automatiquement sur chaque `push` / `pull_request` vers `main` :
1. `terraform fmt -check -recursive`
2. `terraform init -backend=false`
3. `terraform validate`
4. Scan sécurité **`trivy config .`** bloquant sur `HIGH` et `CRITICAL`.

---

## Estimation et maîtrise des coûts (ordre de grandeur `eu-west-3`)

| Composant | Configuration par défaut | Coût mensuel estimé (USD) | Levier d'optimisation |
| :--- | :--- | :---: | :--- |
| **Control Plane EKS** | 1 cluster managé | ~73 \$ | Mutualiser plusieurs environnements via namespaces en hors-prod |
| **Node Group EKS** | 2 × `m7i-flex.large` On-Demand | ~60 \$ | Éligible Free Tier AWS ; passer en Spot ou `t3.small` si besoin (`eks_node_instance_types`) |
| **NAT Gateway** | `single_nat_gateway = true` (1 NAT) | ~33 \$ + trafic | 1 seule NAT Gateway par défaut (~33 \$ économisés vs 1 par AZ) |
| **Amazon ECR** | Chiffrement KMS + Lifecycle 15 images | < 2 \$ | Expiration automatique des images non taggées (7j) et anciennes (> 15) |
| **KMS & CloudWatch** | 2 clés KMS + Flow Logs (rétention 14j) | ~3–5 \$ | Rétention limitée à 14 jours |
| **Total estimé** | **Socle complet 24/7** | **~170–175 \$ / mois** | `terraform destroy` immédiat après démonstration |

