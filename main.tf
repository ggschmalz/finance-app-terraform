terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

# ==========================================
# 1. Camada de Rede (VPC, Subnets, SG)
# ==========================================
module "networking" {
  source = "./modules/networking"

  project_name = var.project_name
  environment  = var.environment
  vpc_cidr     = var.vpc_cidr
}

# ==========================================
# 2. Banco de Dados Gerenciado (PostgreSQL)
# ==========================================
module "rds" {
  source = "./modules/rds"

  project_name          = var.project_name
  environment           = var.environment
  database_subnet_ids   = module.networking.database_subnet_ids
  rds_security_group_id = module.networking.rds_security_group_id

  db_name          = var.db_name
  db_username      = var.db_username
  db_password      = var.db_password
  instance_class   = var.db_instance_class
  postgres_version = var.postgres_version
}

# ==========================================
# 3. Frontend Estático (S3 + CloudFront CDN)
# ==========================================
module "frontend_s3_cf" {
  source = "./modules/frontend_s3_cf"

  project_name = var.project_name
  environment  = var.environment
}

# ==========================================
# 4. Backend (AWS Elastic Beanstalk)
# ==========================================
module "backend_eb" {
  source = "./modules/backend_eb"

  project_name              = var.project_name
  environment               = var.environment
  vpc_id                    = module.networking.vpc_id
  public_subnet_ids         = module.networking.public_subnet_ids
  backend_security_group_id = module.networking.backend_security_group_id

  instance_type           = var.ec2_instance_type
  django_secret_key       = var.django_secret_key
  django_debug            = var.django_debug
  allowed_hosts           = var.allowed_hosts
  db_name                 = module.rds.db_name
  db_username             = module.rds.username
  db_password             = var.db_password
  db_host                 = module.rds.address
  db_port                 = module.rds.port
  google_oauth2_client_id = var.google_oauth2_client_id
  cors_allowed_origins    = "${module.frontend_s3_cf.app_url},http://localhost:5173"
}

# ==========================================
# 5. Evidências de Automação & Self-Healing
# ==========================================
module "test_reports" {
  source = "./modules/test_reports"

  project_name = var.project_name
  environment  = var.environment
}
