variable "project_name" {
  description = "Nome do projeto para identificação de recursos"
  type        = string
}

variable "vpc_id" {
  description = "ID da VPC onde o Security Group será criado"
  type        = string
}

variable "allowed_ssh_ip" {
  description = "IP ou bloco CIDR autorizado para acesso SSH de contingência"
  type        = string
  default     = "127.0.0.1/32"
}

variable "environment" {
  description = "Ambiente de implantação"
  type        = string
  default     = "prod"
}

