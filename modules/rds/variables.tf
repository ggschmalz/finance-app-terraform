variable "project_name" {
  description = "Nome do projeto"
  type        = string
}

variable "environment" {
  description = "Ambiente de deploy"
  type        = string
  default     = "dev"
}

variable "database_subnet_ids" {
  description = "Lista de subnets privadas para o DB Subnet Group"
  type        = list(string)
}

variable "rds_security_group_id" {
  description = "ID do Security Group do RDS"
  type        = string
}

variable "db_name" {
  description = "Nome do banco de dados inicial"
  type        = string
  default     = "finance_db"
}

variable "db_username" {
  description = "Usuário master do banco"
  type        = string
  default     = "postgres"
}

variable "db_password" {
  description = "Senha do banco de dados"
  type        = string
  sensitive   = true
}

variable "instance_class" {
  description = "Classe da instância RDS (ex: db.t4g.micro, db.t3.micro para Free Tier)"
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage" {
  description = "Espaço alocado em GB (Free Tier cobre até 20GB)"
  type        = number
  default     = 20
}

variable "postgres_version" {
  description = "Versão do PostgreSQL"
  type        = string
  default     = "16.4"
}
