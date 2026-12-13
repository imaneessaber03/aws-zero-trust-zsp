
data "aws_iam_role" "bootstrap" {
  name = "AccountFullAccessRole"
}

data "aws_iam_policy_document" "lab_trust" {
  statement {
    sid     = "AllowBootstrapRole"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type = "AWS"

      identifiers = [
        data.aws_iam_role.bootstrap.arn
      ]
    }
  }
}

resource "aws_iam_role" "developer" {
  name                 = "${local.name_prefix}-DeveloperRole"
  description          = "Restricted developer role for the Zero Trust laboratory"
  assume_role_policy   = data.aws_iam_policy_document.lab_trust.json
  permissions_boundary = aws_iam_policy.developer_boundary.arn
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "developer" {
  role       = aws_iam_role.developer.name
  policy_arn = aws_iam_policy.developer.arn
}

resource "aws_iam_role" "auditor" {
  name                 = "${local.name_prefix}-AuditorRole"
  description          = "Read-only auditor role for the Zero Trust laboratory"
  assume_role_policy   = data.aws_iam_policy_document.lab_trust.json
  permissions_boundary = aws_iam_policy.auditor_boundary.arn
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "auditor" {
  role       = aws_iam_role.auditor.name
  policy_arn = aws_iam_policy.auditor.arn
}
