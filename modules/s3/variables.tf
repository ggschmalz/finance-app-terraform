variable "project_name" {
  description = "Nome do projeto para prefixo do bucket"
  type        = string
}

variable "environment" {
  description = "Ambiente de implantação"
  type        = string
  default     = "prod"
}

