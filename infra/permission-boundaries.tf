
# Developer permission boundary

resource "aws_iam_policy" "developer_boundary" {
  name        = "${local.name_prefix}-DeveloperBoundary"
  description = "Independent maximum permissions for developers"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "AllowListLabPrefix"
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
        Sid    = "AllowReadWriteLabObjects"
        Effect = "Allow"

        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]

        Resource = local.object_arn
      },
      {
        Sid    = "DenySensitiveOperations"
        Effect = "Deny"

        Action = [
          "iam:*",
          "sts:AssumeRole",
          "s3:DeleteObject",
          "s3:DeleteObjectVersion",
          "s3:DeleteBucket",
          "s3:PutBucketPolicy",
          "s3:DeleteBucketPolicy",
          "s3:PutBucketPublicAccessBlock",
          "s3:PutAccountPublicAccessBlock",
          "cloudtrail:StopLogging",
          "cloudtrail:DeleteTrail"
        ]

        Resource = "*"
      },

      {
        Sid    = "AllowAuthorizedJITFunctions"
        Effect = "Allow"
        Action = "lambda:InvokeFunction"

        Resource = [
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITRequest",
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITRequest:$LATEST",
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITBroker",
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITBroker:$LATEST"
        ]
      },
      {
        Sid    = "DenyUnauthorizedLambdaInvocation"
        Effect = "Deny"
        Action = "lambda:InvokeFunction"

        NotResource = [
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITRequest",
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITRequest:$LATEST",
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITBroker",
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITBroker:$LATEST"
        ]
      },
      {
        Sid      = "DenyLegacyAsyncInvocation"
        Effect   = "Deny"
        Action   = "lambda:InvokeAsync"
        Resource = "*"
      }

    ]
  })
}

# Auditor permission boundary

resource "aws_iam_policy" "auditor_boundary" {
  name        = "${local.name_prefix}-AuditorBoundary"
  description = "Independent maximum read-only audit permissions"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "AllowListLabPrefix"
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
        Sid      = "AllowReadLabObjects"
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = local.object_arn
      },
      {
        Sid      = "AllowListIAMRoles"
        Effect   = "Allow"
        Action   = ["iam:ListRoles"]
        Resource = "*"
      },
      {
        Sid    = "AllowReadLabIAMRoles"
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
        Sid    = "AllowReadLabIAMPolicies"
        Effect = "Allow"

        Action = [
          "iam:GetPolicy",
          "iam:GetPolicyVersion"
        ]

        Resource = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:policy/ZTLab-*"
      },
      {
        Sid      = "AllowCloudTrailLookup"
        Effect   = "Allow"
        Action   = ["cloudtrail:LookupEvents"]
        Resource = "*"
      },
      {
        Sid    = "DenySensitiveOperations"
        Effect = "Deny"

        Action = [
          "iam:Create*",
          "iam:Delete*",
          "iam:Put*",
          "iam:Attach*",
          "iam:Detach*",
          "iam:Update*",
          "iam:SetDefaultPolicyVersion",
          "iam:PassRole",
          "sts:AssumeRole",
          "s3:Put*",
          "s3:Delete*",
          "cloudtrail:StopLogging",
          "cloudtrail:DeleteTrail"
        ]

        Resource = "*"
      }
    ]
  })
}

# JIT administrator permission boundary

resource "aws_iam_policy" "jit_admin_boundary" {
  name        = "${local.name_prefix}-JITAdminBoundary"
  description = "Independent maximum permissions for JIT sessions"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "AllowListLabPrefix"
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
        Sid    = "AllowManageLabObjects"
        Effect = "Allow"

        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]

        Resource = local.object_arn
      },
      {
        Sid      = "AllowListIAMRoles"
        Effect   = "Allow"
        Action   = ["iam:ListRoles"]
        Resource = "*"
      },
      {
        Sid    = "AllowReadLabIAMRoles"
        Effect = "Allow"

        Action = [
          "iam:GetRole",
          "iam:ListAttachedRolePolicies"
        ]

        Resource = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/ZTLab-*"
      },
      {
        Sid    = "DenyPrivilegeEscalation"
        Effect = "Deny"

        Action = [
          "iam:Create*",
          "iam:Delete*",
          "iam:Put*",
          "iam:Attach*",
          "iam:Detach*",
          "iam:Update*",
          "iam:SetDefaultPolicyVersion",
          "iam:PassRole",
          "sts:AssumeRole"
        ]

        Resource = "*"
      },
      {
        Sid    = "DenySecurityControlModification"
        Effect = "Deny"

        Action = [
          "s3:DeleteBucket",
          "s3:PutBucketPolicy",
          "s3:DeleteBucketPolicy",
          "s3:PutBucketPublicAccessBlock",
          "s3:PutAccountPublicAccessBlock",
          "cloudtrail:StopLogging",
          "cloudtrail:DeleteTrail",
          "lambda:UpdateFunctionCode",
          "lambda:UpdateFunctionConfiguration",
          "lambda:DeleteFunction"
        ]

        Resource = "*"
      }
    ]
  })
}
