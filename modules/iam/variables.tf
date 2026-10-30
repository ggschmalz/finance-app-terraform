variable "project_name" {
  description = "Nome do projeto para prefixo de IAM roles e policies"
  type        = string
}

variable "s3_bucket_arn" {
  description = "ARN do bucket S3 de backup"
  type        = string
}

variable "environment" {
  description = "Ambiente de implantação"
  type        = string
  default     = "prod"
}

