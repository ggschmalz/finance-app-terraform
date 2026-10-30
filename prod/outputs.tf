output "ec2_instance_id" {
  description = "ID da instância EC2 criada (usado no GitLab CI para o AWS SSM)"
  value       = module.ec2.instance_id
}

output "ec2_public_ip" {
  description = "Endereço IP público da aplicação (Elastic IP)"
  value       = module.ec2.public_ip
}

output "vpc_id" {
  description = "ID da VPC"
  value       = module.vpc.vpc_id
}

output "s3_backup_bucket" {
  description = "Nome do bucket S3 de backups"
  value       = module.s3.s3_bucket_id
}

output "ecr_repository_urls" {
  description = "URLs dos repositórios ECR para publicação de imagens Docker"
  value       = module.ecr.repository_urls
}

