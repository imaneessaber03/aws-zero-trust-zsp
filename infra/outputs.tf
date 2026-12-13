
data "aws_caller_identity" "current" {}

output "aws_connection_verified" {
  description = "AWS authentication verification"
  value       = data.aws_caller_identity.current.account_id != ""
}

output "aws_region" {
  description = "Configured AWS region"
  value       = var.aws_region
}

output "project_name" {
  description = "Security laboratory project name"
  value       = var.project_name
}

output "lab_bucket_name" {
  description = "Name of the protected laboratory S3 bucket"
  value       = aws_s3_bucket.lab.bucket
  sensitive   = true
}
