variable "project_name" {
  description = "Nome do projeto"
  type        = string
}

variable "environment" {
  description = "Ambiente de deploy"
  type        = string
  default     = "dev"
}

variable "vpc_id" {
  description = "ID da VPC"
  type        = string
}

variable "public_subnet_ids" {
  description = "Subnets públicas para alocar a instância Beanstalk"
  type        = list(string)
}

variable "backend_security_group_id" {
  description = "Security Group ID para a instância EC2"
  type        = string
}

variable "instance_type" {
  description = "Tipo da instância EC2 (Free Tier: t3.micro)"
  type        = string
  default     = "t3.micro"
}

variable "django_secret_key" {
  description = "SECRET_KEY do Django"
  type        = string
  sensitive   = true
}

variable "django_debug" {
  description = "Modo debug do Django"
  type        = string
  default     = "False"
}

variable "allowed_hosts" {
  description = "ALLOWED_HOSTS do Django"
  type        = string
  default     = "*"
}

variable "db_name" {
  description = "Nome do banco de dados"
  type        = string
}

variable "db_username" {
  description = "Usuário do banco de dados"
  type        = string
}

variable "db_password" {
  description = "Senha do banco de dados"
  type        = string
  sensitive   = true
}

variable "db_host" {
  description = "Host do RDS"
  type        = string
}

variable "db_port" {
  description = "Porta do RDS"
  type        = number
  default     = 5432
}

variable "google_oauth2_client_id" {
  description = "Client ID do Google OAuth2"
  type        = string
}

variable "cors_allowed_origins" {
  description = "Origens permitidas no CORS (incluindo URL do CloudFront)"
  type        = string
  default     = ""
}
