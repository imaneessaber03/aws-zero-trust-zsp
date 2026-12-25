
# Scheduled JIT expiration verification
resource "aws_cloudwatch_event_rule" "jit_expiration" {
  name                = "${local.name_prefix}-JITExpiration"
  description         = "Periodically verify expired JIT requests and sessions"
  schedule_expression = "rate(5 minutes)"
  state               = "ENABLED"
}

# Invoke the revocation Lambda for expiration checks
resource "aws_cloudwatch_event_target" "jit_expiration" {
  rule      = aws_cloudwatch_event_rule.jit_expiration.name
  target_id = "JITExpirationLambda"
  arn       = aws_lambda_function.jit["revocation"].arn

  input = jsonencode({
    action = "EXPIRE"
  })

  retry_policy {
    maximum_event_age_in_seconds = 300
    maximum_retry_attempts       = 2
  }
}

# Allow only the designated EventBridge rule
# to invoke the revocation Lambda
resource "aws_lambda_permission" "jit_expiration" {
  statement_id  = "AllowEventBridgeJITExpiration"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.jit["revocation"].function_name
  principal     = "events.amazonaws.com"

  source_arn     = aws_cloudwatch_event_rule.jit_expiration.arn
  source_account = data.aws_caller_identity.current.account_id
}
