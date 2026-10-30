variable "aws_region" {
  description = "Região da AWS"
  type        = string
}

variable "project_name" {
  description = "Nome do projeto para prefixo de recursos"
  type        = string
}

variable "environment" {
  description = "Ambiente (prod, dev)"
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  description = "Bloco CIDR da VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Bloco CIDR da Subnet Pública"
  type        = string
  default     = "10.0.1.0/24"
}

