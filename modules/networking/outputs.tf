output "vpc_id" {
  description = "ID da VPC criada"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Lista dos IDs das subnets públicas"
  value       = [aws_subnet.public_1.id, aws_subnet.public_2.id]
}

output "database_subnet_ids" {
  description = "Lista dos IDs das subnets de banco de dados"
  value       = [aws_subnet.database_1.id, aws_subnet.database_2.id]
}

output "backend_security_group_id" {
  description = "ID do Security Group do backend"
  value       = aws_security_group.backend.id
}

output "rds_security_group_id" {
  description = "ID do Security Group do RDS"
  value       = aws_security_group.rds.id
}
