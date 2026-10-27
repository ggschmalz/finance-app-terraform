output "bucket_id" {
  description = "Nome do bucket S3 criado para armazenar relatórios de teste"
  value       = aws_s3_bucket.test_reports.id
}

output "bucket_arn" {
  description = "ARN do bucket S3 de relatórios"
  value       = aws_s3_bucket.test_reports.arn
}
