variable "aws_region" {
  description = "Região da AWS para o provisionamento dos recursos"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Identificador principal do projeto"
  type        = string
  default     = "finance-app"
}

variable "environment" {
  description = "Ambiente de implantação (dev, homolog, prod)"
  type        = string
  default     = "dev"
}

# ==========================================
# Rede
# ==========================================
variable "vpc_cidr" {
  description = "Bloco CIDR da VPC"
  type        = string
  default     = "10.0.0.0/16"
}

# ==========================================
# Banco de Dados (RDS PostgreSQL)
# ==========================================
variable "db_name" {
  description = "Nome do banco de dados relacional"
  type        = string
  default     = "finance_db"
}

variable "db_username" {
  description = "Usuário master do PostgreSQL"
  type        = string
  default     = "postgres"
}

variable "db_password" {
  description = "Senha do usuário master do PostgreSQL"
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "Tamanho da instância RDS (db.t4g.micro ou db.t3.micro elegíveis ao Free Tier)"
  type        = string
  default     = "db.t4g.micro"
}

variable "postgres_version" {
  description = "Versão do PostgreSQL no RDS"
  type        = string
  default     = "16.4"
}

# ==========================================
# Backend (Elastic Beanstalk / EC2)
# ==========================================
variable "ec2_instance_type" {
  description = "Tipo da instância EC2 utilizada no Elastic Beanstalk (t3.micro elegível ao Free Tier)"
  type        = string
  default     = "t3.micro"
}

variable "django_secret_key" {
  description = "Chave criptográfica SECRET_KEY da aplicação Django"
  type        = string
  sensitive   = true
}

variable "django_debug" {
  description = "Ativar ou desativar o modo DEBUG do Django (manter False em produção)"
  type        = string
  default     = "False"
}

variable "allowed_hosts" {
  description = "Hosts autorizados no Django (ALLOWED_HOSTS)"
  type        = string
  default     = "*"
}

variable "google_oauth2_client_id" {
  description = "Client ID do Google Cloud Console para login federado"
  type        = string
  default     = "662162479617-pnmkdj5j19vkju5nucuvbmtbll6lv6ip.apps.googleusercontent.com"
}
