
# DynamoDB table for JIT access requests
resource "aws_dynamodb_table" "jit_requests" {
  name         = "${local.name_prefix}-JITRequests"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "request_id"

  attribute {
    name = "request_id"
    type = "S"
  }

  # Automatic cleanup of expired records
  ttl {
    attribute_name = "ttl"
    enabled        = true
  }

  # Required for controlled laboratory cleanup
  deletion_protection_enabled = false

  tags = {
    Name           = "JIT Access Requests"
    Classification = "SecurityMetadata"
    Purpose        = "ZeroStandingPrivilege"
  }
}
