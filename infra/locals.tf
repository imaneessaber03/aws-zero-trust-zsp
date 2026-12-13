
locals {
  name_prefix = "ZTLab"

  bucket_name = "${var.project_name}-${data.aws_caller_identity.current.account_id}-${var.aws_region}"

  bucket_arn = "arn:aws:s3:::${local.bucket_name}"

  object_arn = "${local.bucket_arn}/lab/*"
}
