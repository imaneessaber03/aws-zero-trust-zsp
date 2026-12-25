
# Independent permission boundary for the Approver
resource "aws_iam_policy" "approver_boundary" {
  name        = "${local.name_prefix}-ApproverBoundary"
  description = "Maximum permissions for the JIT approval role"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowApprovalFunction"
        Effect = "Allow"
        Action = [
          "lambda:InvokeFunction"
        ]
        Resource = [
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITApproval",
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITApproval:$LATEST"
        ]
      },
      {
        Sid    = "DenySensitiveOperations"
        Effect = "Deny"
        Action = [
          "iam:*",
          "sts:AssumeRole",
          "s3:*",
          "dynamodb:*",
          "lambda:UpdateFunctionCode",
          "lambda:UpdateFunctionConfiguration",
          "lambda:DeleteFunction"
        ]
        Resource = "*"
      },

      {
        Sid    = "DenyUnauthorizedLambdaInvocation"
        Effect = "Deny"
        Action = "lambda:InvokeFunction"

        NotResource = [
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITApproval",
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITApproval:$LATEST"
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

# Approver identity policy
resource "aws_iam_policy" "approver" {
  name        = "${local.name_prefix}-ApproverPolicy"
  description = "Allow controlled JIT approval operations"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "InvokeApprovalFunction"
        Effect = "Allow"
        Action = [
          "lambda:InvokeFunction"
        ]
        Resource = [
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITApproval",
          "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-JITApproval:$LATEST"
        ]
      }
    ]
  })
}

# JIT Approver role
resource "aws_iam_role" "approver" {
  name                 = "${local.name_prefix}-ApproverRole"
  description          = "Role responsible for approving or rejecting JIT requests"
  assume_role_policy   = data.aws_iam_policy_document.lab_trust.json
  permissions_boundary = aws_iam_policy.approver_boundary.arn
  max_session_duration = 3600
}

# Attach the Approver permission policy
resource "aws_iam_role_policy_attachment" "approver" {
  role       = aws_iam_role.approver.name
  policy_arn = aws_iam_policy.approver.arn
}
