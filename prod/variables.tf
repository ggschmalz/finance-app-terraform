variable "aws_region" {
  description = "Região da AWS para o provisionamento"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nome do projeto para identificação e tags dos recursos"
  type        = string
  default     = "finance-app"
}

variable "environment" {
  description = "Ambiente de implantação"
  type        = string
  default     = "prod"
}

variable "instance_type" {
  description = "Tipo da instância EC2 (Recomendado: t3.small para suportar PostgreSQL + Backend + Redis)"
  type        = string
  default     = "t3.small"
}

variable "root_volume_size" {
  description = "Tamanho do volume gp3 raiz em GB"
  type        = number
  default     = 30
}

variable "swap_size_mb" {
  description = "Memória swap configurada no boot da instância em MB"
  type        = number
  default     = 4096
}

variable "key_name" {
  description = "Nome da chave SSH (.pem) criada no console AWS para contingência"
  type        = string
}

variable "allowed_ssh_ip" {
  description = "IP autorizado para acesso SSH de contingência (ex: 177.10.20.30/32)"
  type        = string
  default     = "127.0.0.1/32"
}

variable "enable_eip" {
  description = "Habilitar Elastic IP fixo para manter endereço estático no DNS"
  type        = bool
  default     = true
}

