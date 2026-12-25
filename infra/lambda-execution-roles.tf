
# Execution role for the JIT Request function
resource "aws_iam_role" "jit_request_execution" {
  name                 = "${local.name_prefix}-JITRequestExecutionRole"
  description          = "Execution role for JIT request creation"
  assume_role_policy   = data.aws_iam_policy_document.jit_broker_trust.json
  max_session_duration = 3600
}

# Execution role for the JIT Approval function
resource "aws_iam_role" "jit_approval_execution" {
  name                 = "${local.name_prefix}-JITApprovalExecutionRole"
  description          = "Execution role for JIT approval decisions"
  assume_role_policy   = data.aws_iam_policy_document.jit_broker_trust.json
  max_session_duration = 3600
}

# Execution role for the JIT Revocation function
resource "aws_iam_role" "jit_revocation" {
  name                 = "${local.name_prefix}-JITRevocationRole"
  description          = "Execution role for JIT session revocation"
  assume_role_policy   = data.aws_iam_policy_document.jit_broker_trust.json
  max_session_duration = 3600
}
