variable "project_name" {
  description = "Nome do projeto para identificação de recursos"
  type        = string
}

variable "instance_type" {
  description = "Tipo de instância EC2 (Recomendado: t3.small para suportar PostgreSQL + Backend + Redis ou t3.micro com swap de 4GB)"
  type        = string
  default     = "t3.small"
}

variable "root_volume_size" {
  description = "Tamanho do disco gp3 raiz em GB (Recomendado: 30GB para imagens Docker, banco de dados e uploads)"
  type        = number
  default     = 30
}

variable "swap_size_mb" {
  description = "Tamanho da memória swap em MB"
  type        = number
  default     = 4096
}

variable "key_name" {
  description = "Nome da chave SSH (.pem) criada na AWS para emergências"
  type        = string
}

variable "security_group_id" {
  description = "ID do Security Group atribuído à instância"
  type        = string
}

variable "subnet_id" {
  description = "ID da Subnet pública onde a instância será alocada"
  type        = string
}

variable "iam_instance_profile" {
  description = "Nome do IAM Instance Profile anexado à instância"
  type        = string
}

variable "enable_eip" {
  description = "Habilitar Elastic IP fixo para a instância (previne alteração de IP ao reiniciar)"
  type        = bool
  default     = true
}

variable "environment" {
  description = "Ambiente de implantação"
  type        = string
  default     = "prod"
}

variable "s3_backup_bucket" {
  description = "Nome do bucket S3 de backups para automação no host"
  type        = string
  default     = ""
}

