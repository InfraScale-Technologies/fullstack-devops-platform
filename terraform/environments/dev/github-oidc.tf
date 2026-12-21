data "tls_certificate" "github" {\n  url = "https://token.actions.githubusercontent.com"\n}\n\nresource "aws_iam_openid_connect_provider" "github" {
  count           = var.enable_github_oidc_role ? 1 : 0
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.github.certificates[0].sha1_fingerprint]
}

resource "aws_iam_role" "github_actions" {
  count = var.enable_github_oidc_role ? 1 : 0
  name  = "${var.project_name}-${var.environment}-github-actions"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = { Federated = aws_iam_openid_connect_provider.github[0].arn }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
        }
        StringLike = {
          "token.actions.githubusercontent.com:sub" = "repo:${var.github_org}/${var.github_repo}:ref:refs/heads/${var.github_branch}"
        }
      }
    }]
  })
}

# Scope this policy further for a production organization. This project role is
# intentionally a deployer role; separate plan/apply roles are recommended in production.
resource "aws_iam_role_policy" "github_actions" {
  count = var.enable_github_oidc_role ? 1 : 0
  name  = "github-actions-deploy"
  role  = aws_iam_role.github_actions[0].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = ["ecr:GetAuthorizationToken"]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability", "ecr:CompleteLayerUpload",
          "ecr:InitiateLayerUpload", "ecr:PutImage", "ecr:UploadLayerPart",
          "ecr:BatchGetImage", "ecr:GetDownloadUrlForLayer"
        ]
        Resource = [aws_ecr_repository.frontend.arn, aws_ecr_repository.backend.arn, aws_ecr_repository.database.arn]
      },
      {
        Effect = "Allow"
        Action = ["eks:DescribeCluster"]
        Resource = [aws_eks_cluster.this.arn]
      },
      {
        Effect = "Allow"
        Action = [
          "ec2:*", "eks:*", "iam:*", "ecr:*", "elasticloadbalancing:*",
          "autoscaling:*", "logs:*", "cloudwatch:*", "kms:DescribeKey",
          "kms:CreateGrant", "kms:ListGrants", "kms:RevokeGrant",
          "s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket",
          "sts:GetCallerIdentity", "tag:GetResources", "tag:TagResources",
          "tag:UntagResources"
        ]
        Resource = "*"
      }
    ]
  })
}


resource "aws_eks_access_entry" "github_actions" {
  count         = var.enable_github_oidc_role ? 1 : 0
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = aws_iam_role.github_actions[0].arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "github_actions" {
  count         = var.enable_github_oidc_role ? 1 : 0
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = aws_iam_role.github_actions[0].arn
  policy_arn    = "arn:${data.aws_partition.current.partition}:eks::aws:cluster-access-policy/AmazonEKSAdminPolicy"
  access_scope {
    type       = "namespace"
    namespaces = ["fullstack"]
  }
  depends_on = [aws_eks_access_entry.github_actions]
}
