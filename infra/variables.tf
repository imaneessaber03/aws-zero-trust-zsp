
variable "aws_region" {
  description = "AWS region used by the laboratory"
  type        = string
  default     = "eu-north-1"
}

variable "aws_profile" {
  description = "AWS CLI authentication profile"
  type        = string
  default     = "zero-trust-lab"
}

variable "project_name" {
  description = "Name of the security project"
  type        = string
  default     = "aws-zero-trust-zsp"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "lab"
}
