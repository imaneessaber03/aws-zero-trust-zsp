
# JIT Broker trust policy
data "aws_iam_policy_document" "jit_broker_trust" {
  statement {
    sid     = "AllowLambdaService"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

# Technical role for the JIT broker
resource "aws_iam_role" "jit_broker" {
  name                 = "${local.name_prefix}-JITBrokerRole"
  description          = "Technical execution role for the JIT access broker"
  assume_role_policy   = data.aws_iam_policy_document.jit_broker_trust.json
  max_session_duration = 3600
}

# JIT Administrator trust policy
data "aws_iam_policy_document" "jit_admin_trust" {
  statement {
    sid     = "AllowOnlyJITBroker"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = [aws_iam_role.jit_broker.arn]
    }
  }
}

# Privileged JIT role
resource "aws_iam_role" "jit_admin" {
  name                 = "${local.name_prefix}-JITAdminRole"
  description          = "Temporary privileged role for approved JIT requests"
  assume_role_policy   = data.aws_iam_policy_document.jit_admin_trust.json
  permissions_boundary = aws_iam_policy.jit_admin_boundary.arn
  max_session_duration = 3600
}

# Attach the existing JIT permission policy
resource "aws_iam_role_policy_attachment" "jit_admin" {
  role       = aws_iam_role.jit_admin.name
  policy_arn = aws_iam_policy.jit_admin.arn
}
