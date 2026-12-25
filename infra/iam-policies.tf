
resource "aws_iam_policy" "developer" {
  name        = "${local.name_prefix}-DeveloperPolicy"
  description = "Restricted development access to laboratory S3 objects"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "ListLabPrefix"
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = local.bucket_arn

        Condition = {
          StringLike = {
            "s3:prefix" = ["lab/", "lab/*"]
          }
        }
      },
      {
        Sid    = "ReadWriteLabObjects"
        Effect = "Allow"

        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]

        Resource = local.object_arn
      },

      {
        Sid    = "AllowJITWorkflow"
        Effect = "Allow"
        Action = "lambda:InvokeFunction"

        Resource = [
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITRequest",
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITRequest:$LATEST",
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITBroker",
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITBroker:$LATEST"
        ]
      }

    ]
  })
}

resource "aws_iam_policy" "auditor" {
  name        = "${local.name_prefix}-AuditorPolicy"
  description = "Read-only access for security auditing"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "ListLabPrefix"
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = local.bucket_arn

        Condition = {
          StringLike = {
            "s3:prefix" = ["lab/", "lab/*"]
          }
        }
      },
      {
        Sid      = "ReadLabObjects"
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = local.object_arn
      },
      {
        Sid    = "ListIAMRoles"
        Effect = "Allow"
        Action = ["iam:ListRoles"]

        Resource = "*"
      },
      {
        Sid    = "ReadLabIAMRoles"
        Effect = "Allow"

        Action = [
          "iam:GetRole",
          "iam:ListAttachedRolePolicies",
          "iam:ListRolePolicies",
          "iam:GetRolePolicy"
        ]

        Resource = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/ZTLab-*"
      },
      {
        Sid    = "ReadLabIAMPolicies"
        Effect = "Allow"

        Action = [
          "iam:GetPolicy",
          "iam:GetPolicyVersion"
        ]

        Resource = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:policy/ZTLab-*"
      },
      {
        Sid      = "ReadCloudTrailEvents"
        Effect   = "Allow"
        Action   = ["cloudtrail:LookupEvents"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_policy" "jit_admin" {
  name        = "${local.name_prefix}-JITAdminPolicy"
  description = "Restricted privileged access for approved JIT sessions"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "ListLabPrefix"
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = local.bucket_arn

        Condition = {
          StringLike = {
            "s3:prefix" = ["lab/", "lab/*"]
          }
        }
      },
      {
        Sid    = "ManageLabObjects"
        Effect = "Allow"

        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]

        Resource = local.object_arn
      },
      {
        Sid      = "ListIAMRoles"
        Effect   = "Allow"
        Action   = ["iam:ListRoles"]
        Resource = "*"
      },
      {
        Sid    = "ReadLabIAMRoles"
        Effect = "Allow"

        Action = [
          "iam:GetRole",
          "iam:ListAttachedRolePolicies"
        ]

        Resource = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/ZTLab-*"
      }
    ]
  })
}
