resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [var.github_oidc_thumbprint]
}

resource "aws_iam_role" "github_actions_role" {
  name               = "github-actions-tooling-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "${aws_iam_openid_connect_provider.github.arn}"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringLike": {
          "token.actions.githubusercontent.com:sub": [
            "repo:Tagomata/terraform-aws-lab:ref:refs/heads/dev",
            "repo:Tagomata/terraform-aws-lab:ref:refs/heads/stage",
            "repo:Tagomata/terraform-aws-lab:ref:refs/heads/master"
          ]
        }
      }
    }
  ]
}
EOF

  #  tags = {
  #    Environment = var.stack_id
  #  }
}

resource "aws_iam_role_policy" "github_actions_permissions" {
  role = aws_iam_role.github_actions_role.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowAssumeRole"
        Effect = "Allow"
        Action = "sts:AssumeRole"
        Resource = "*"
      },
      {
        Sid    = "AllowBackendS3"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ]
        Resource = [
          data.aws_s3_bucket.tfstate.arn,
          "${data.aws_s3_bucket.tfstate.arn}/*"
        ]
      },
      {
        Sid    = "AllowDynamoDBLocks"
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:DeleteItem"
        ]
        Resource = data.aws_dynamodb_table.terraform_locks.arn
      }
    ]
  })
}