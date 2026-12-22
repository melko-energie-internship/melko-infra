module "oidc_provider" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-github-oidc-provider"
  version = "~> 5.0"

  create = var.create_oidc_provider
}

data "aws_iam_policy_document" "ecr_push" {
  statement {
    sid       = "ECRAuthToken"
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid    = "ECRRepositoryPushPull"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:CompleteLayerUpload",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
      "ecr:InitiateLayerUpload",
      "ecr:PutImage",
      "ecr:UploadLayerPart",
    ]
    resources = [var.ecr_repository_arn]
  }
}

resource "aws_iam_policy" "ecr_push" {
  name        = "${var.role_name}-ecr-policy"
  description = "Permissions minimales de push/pull sur le dépôt ECR ${var.ecr_repository_arn}"
  policy      = data.aws_iam_policy_document.ecr_push.json
}

module "github_oidc_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-github-oidc-role"
  version = "~> 5.0"

  name = var.role_name
  subjects = [
    "repo:${var.github_org}/${var.github_repo}:ref:refs/heads/${var.github_branch}",
    "repo:${var.github_org}@*/${var.github_repo}@*:ref:refs/heads/${var.github_branch}",
  ]

  policies = {
    ECRPush = aws_iam_policy.ecr_push.arn
  }

  depends_on = [module.oidc_provider]
}

