variable "project_name" {
  description = "Nome do projeto"
  type        = string
}

variable "environment" {
  description = "Ambiente de deploy (ex: dev, prod)"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "Bloco CIDR da VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_1_cidr" {
  description = "CIDR para subnet pública 1"
  type        = string
  default     = "10.0.1.0/24"
}

variable "public_subnet_2_cidr" {
  description = "CIDR para subnet pública 2"
  type        = string
  default     = "10.0.2.0/24"
}

variable "database_subnet_1_cidr" {
  description = "CIDR para subnet de banco 1"
  type        = string
  default     = "10.0.11.0/24"
}

variable "database_subnet_2_cidr" {
  description = "CIDR para subnet de banco 2"
  type        = string
  default     = "10.0.12.0/24"
}
