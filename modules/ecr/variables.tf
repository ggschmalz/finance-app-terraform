variable "project_name" {
  description = "Nome do projeto para prefixo dos repositórios"
  type        = string
}

variable "repositories" {
  description = "Lista de componentes/serviços que terão repositórios ECR (ex: backend, frontend)"
  type        = list(string)
  default     = ["backend", "frontend"]
}

variable "environment" {
  description = "Ambiente de implantação"
  type        = string
  default     = "prod"
}

