output "frontend_url" {
  description = "URL pública de acesso ao Frontend via CloudFront CDN (HTTPS)"
  value       = module.frontend_s3_cf.app_url
}

output "frontend_s3_bucket" {
  description = "Nome do Bucket S3 de destino dos arquivos estáticos do Frontend"
  value       = module.frontend_s3_cf.s3_bucket_name
}

output "cloudfront_distribution_id" {
  description = "ID da Distribuição CloudFront (para invalidação de cache)"
  value       = module.frontend_s3_cf.cloudfront_distribution_id
}

output "backend_url" {
  description = "URL pública de acesso à API do Backend via Elastic Beanstalk"
  value       = module.backend_eb.endpoint_url
}

output "backend_cname" {
  description = "CNAME do ambiente Elastic Beanstalk"
  value       = module.backend_eb.cname
}

output "rds_endpoint" {
  description = "Endpoint do banco de dados PostgreSQL no RDS"
  value       = module.rds.endpoint
}

output "test_reports_bucket" {
  description = "Nome do Bucket S3 de relatórios Playwright e telemetria do Self-Healing"
  value       = module.test_reports.bucket_id
}
