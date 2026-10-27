output "app_name" {
  description = "Nome da aplicação Elastic Beanstalk"
  value       = aws_elastic_beanstalk_application.this.name
}

output "env_name" {
  description = "Nome do ambiente Elastic Beanstalk"
  value       = aws_elastic_beanstalk_environment.this.name
}

output "cname" {
  description = "CNAME público do Elastic Beanstalk"
  value       = aws_elastic_beanstalk_environment.this.cname
}

output "endpoint_url" {
  description = "URL completa do backend"
  value       = "http://${aws_elastic_beanstalk_environment.this.cname}"
}
