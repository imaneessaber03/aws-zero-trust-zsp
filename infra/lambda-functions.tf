
# Lambda deployment configuration
locals {
  jit_lambda_config = {
    request = {
      source_file = "jit_request.py"
      handler     = "jit_request.lambda_handler"
      role_arn    = aws_iam_role.jit_request_execution.arn

      environment = {
        TABLE_NAME = aws_dynamodb_table.jit_requests.name
      }
    }

    approval = {
      source_file = "jit_approval.py"
      handler     = "jit_approval.lambda_handler"
      role_arn    = aws_iam_role.jit_approval_execution.arn

      environment = {
        TABLE_NAME = aws_dynamodb_table.jit_requests.name
      }
    }

    broker = {
      source_file = "jit_broker.py"
      handler     = "jit_broker.lambda_handler"
      role_arn    = aws_iam_role.jit_broker.arn

      environment = {
        TABLE_NAME   = aws_dynamodb_table.jit_requests.name
        JIT_ROLE_ARN = aws_iam_role.jit_admin.arn
        BUCKET_NAME  = aws_s3_bucket.lab.bucket
      }
    }

    revocation = {
      source_file = "jit_revocation.py"
      handler     = "jit_revocation.lambda_handler"
      role_arn    = aws_iam_role.jit_revocation.arn

      environment = {
        TABLE_NAME    = aws_dynamodb_table.jit_requests.name
        JIT_ROLE_NAME = aws_iam_role.jit_admin.name
      }
    }
  }
}

# Automatically package Python source files
data "archive_file" "jit_lambda" {
  for_each = local.jit_lambda_config

  type        = "zip"
  source_file = "${path.module}/../lambda/${each.value.source_file}"
  output_path = "${path.module}/build/${each.key}.zip"
}

# Deploy JIT Lambda functions
resource "aws_lambda_function" "jit" {
  for_each = local.jit_lambda_config

  function_name = local.jit_functions[each.key].name
  description   = "Zero Standing Privilege - JIT ${each.key}"

  role    = each.value.role_arn
  handler = each.value.handler
  runtime = "python3.13"

  filename         = data.archive_file.jit_lambda[each.key].output_path
  source_code_hash = data.archive_file.jit_lambda[each.key].output_base64sha256

  architectures = ["x86_64"]
  memory_size   = 128
  timeout       = 30

  environment {
    variables = each.value.environment
  }

  depends_on = [
    aws_iam_role_policy.jit_request_execution,
    aws_iam_role_policy.jit_approval_execution,
    aws_iam_role_policy.jit_broker_execution,
    aws_iam_role_policy.jit_revocation_execution,
    aws_iam_role_policy.jit_logging,
    aws_cloudwatch_log_group.jit
  ]
}

# Limit asynchronous processing of the JIT broker
resource "aws_lambda_function_event_invoke_config" "jit_broker" {
  function_name = aws_lambda_function.jit["broker"].function_name

  maximum_retry_attempts       = 0
  maximum_event_age_in_seconds = 60
}

