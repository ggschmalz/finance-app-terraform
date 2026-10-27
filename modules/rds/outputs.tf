output "endpoint" {
  description = "Host e porta do banco RDS (ex: host:5432)"
  value       = aws_db_instance.this.endpoint
}

output "address" {
  description = "Hostname puro do RDS"
  value       = aws_db_instance.this.address
}

output "port" {
  description = "Porta do PostgreSQL"
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Nome da base de dados"
  value       = aws_db_instance.this.db_name
}

output "username" {
  description = "Usuário do banco"
  value       = aws_db_instance.this.username
}
