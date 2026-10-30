output "s3_bucket_id" {
  description = "Nome do bucket S3 de backup"
  value       = module.s3_bucket.s3_bucket_id
}

output "s3_bucket_arn" {
  description = "ARN do bucket S3 de backup"
  value       = module.s3_bucket.s3_bucket_arn
}

