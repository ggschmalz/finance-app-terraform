output "s3_bucket_name" {
  description = "Nome do bucket S3 onde a build estática deve ser enviada"
  value       = aws_s3_bucket.frontend.id
}

output "s3_bucket_arn" {
  description = "ARN do bucket S3 do frontend"
  value       = aws_s3_bucket.frontend.arn
}

output "cloudfront_distribution_id" {
  description = "ID da distribuição CloudFront (usado para invalidar cache)"
  value       = aws_cloudfront_distribution.cdn.id
}

output "cloudfront_domain_name" {
  description = "Domínio público do CloudFront"
  value       = aws_cloudfront_distribution.cdn.domain_name
}

output "app_url" {
  description = "URL HTTPS pública da aplicação frontend"
  value       = "https://${aws_cloudfront_distribution.cdn.domain_name}"
}
