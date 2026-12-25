
# Lambda function names and execution roles
locals {
  jit_functions = {
    request = {
      name = "${local.name_prefix}-JITRequest"
      role = aws_iam_role.jit_request_execution.name
    }

    approval = {
      name = "${local.name_prefix}-JITApproval"
      role = aws_iam_role.jit_approval_execution.name
    }

    broker = {
      name = "${local.name_prefix}-JITBroker"
      role = aws_iam_role.jit_broker.name
    }

    revocation = {
      name = "${local.name_prefix}-JITRevocation"
      role = aws_iam_role.jit_revocation.name
    }
  }
}

# JIT Request permissions
resource "aws_iam_role_policy" "jit_request_execution" {
  name = "${local.name_prefix}-JITRequestExecutionPolicy"
  role = aws_iam_role.jit_request_execution.name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "CreateJITRequest"
        Effect   = "Allow"
        Action   = "dynamodb:PutItem"
        Resource = aws_dynamodb_table.jit_requests.arn
      }
    ]
  })
}

# JIT Approval permissions
resource "aws_iam_role_policy" "jit_approval_execution" {
  name = "${local.name_prefix}-JITApprovalExecutionPolicy"
  role = aws_iam_role.jit_approval_execution.name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ProcessJITRequests"
        Effect = "Allow"

        Action = [
          "dynamodb:GetItem",
          "dynamodb:UpdateItem"
        ]

        Resource = aws_dynamodb_table.jit_requests.arn
      }
    ]
  })
}

# JIT Broker permissions
resource "aws_iam_role_policy" "jit_broker_execution" {
  name = "${local.name_prefix}-JITBrokerExecutionPolicy"
  role = aws_iam_role.jit_broker.name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ValidateAndConsumeRequests"
        Effect = "Allow"

        Action = [
          "dynamodb:GetItem",
          "dynamodb:UpdateItem"
        ]

        Resource = aws_dynamodb_table.jit_requests.arn
      },
      {
        Sid      = "AssumeOnlyJITAdminRole"
        Effect   = "Allow"
        Action   = "sts:AssumeRole"
        Resource = aws_iam_role.jit_admin.arn
      }
    ]
  })
}

# JIT Revocation permissions
resource "aws_iam_role_policy" "jit_revocation_execution" {
  name = "${local.name_prefix}-JITRevocationExecutionPolicy"
  role = aws_iam_role.jit_revocation.name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ManageRequestExpiration"
        Effect = "Allow"

        Action = [
          "dynamodb:GetItem",
          "dynamodb:UpdateItem",
          "dynamodb:Scan"
        ]

        Resource = aws_dynamodb_table.jit_requests.arn
      },
      {
        Sid    = "RevokeOnlyJITAdminSessions"
        Effect = "Allow"

        Action = [
          "iam:GetRole",
          "iam:PutRolePolicy"
        ]

        Resource = aws_iam_role.jit_admin.arn
      }
    ]
  })
}

# Dedicated CloudWatch log groups
resource "aws_cloudwatch_log_group" "jit" {
  for_each = local.jit_functions

  name              = "/aws/lambda/${each.value.name}"
  retention_in_days = 7
}

# Restricted logging permissions
resource "aws_iam_role_policy" "jit_logging" {
  for_each = local.jit_functions

  name = "${each.value.name}-LoggingPolicy"
  role = each.value.role

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "WriteOwnFunctionLogs"
        Effect = "Allow"

        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]

        Resource = "${aws_cloudwatch_log_group.jit[each.key].arn}:*"
      }
    ]
  })
}
