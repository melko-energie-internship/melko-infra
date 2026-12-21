locals {
  cluster_name = "${var.project_name}-eks-cluster"
}

module "vpc" {
  source = "./modules/vpc"

  name               = "${var.project_name}-${var.environment}-vpc"
  cidr               = var.vpc_cidr
  azs                = var.availability_zones
  private_subnets    = var.private_subnets
  public_subnets     = var.public_subnets
  single_nat_gateway = var.single_nat_gateway
}

module "ecr" {
  source = "./modules/ecr"

  repository_name = var.ecr_repository_name
}

module "eks" {
  source = "./modules/eks"

  cluster_name           = local.cluster_name
  cluster_version        = var.eks_cluster_version
  vpc_id                 = module.vpc.vpc_id
  private_subnet_ids     = module.vpc.private_subnet_ids
  enable_public_endpoint = var.eks_enable_public_endpoint
  public_access_cidrs    = var.eks_public_access_cidrs
  node_instance_types    = var.eks_node_instance_types
  node_min_size          = var.eks_node_min_size
  node_desired_size      = var.eks_node_desired_size
  node_max_size          = var.eks_node_max_size
}

module "github_oidc" {
  source = "./modules/github-oidc"

  role_name            = "${var.project_name}-github-actions-ecr"
  create_oidc_provider = var.create_github_oidc_provider
  github_org           = var.github_org
  github_repo          = var.github_app_repo
  github_branch        = "main"
  ecr_repository_arn   = module.ecr.repository_arn
}

