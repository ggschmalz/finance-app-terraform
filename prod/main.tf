terraform {
  required_version = ">= 1.3"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.72"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.0"
    }
    time = {
      source  = "hashicorp/time"
      version = ">= 0.9"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "vpc" {
  source       = "../modules/vpc"
  aws_region   = var.aws_region
  project_name = var.project_name
  environment  = var.environment
}

module "security_group" {
  source         = "../modules/security_group"
  project_name   = var.project_name
  environment    = var.environment
  vpc_id         = module.vpc.vpc_id
  allowed_ssh_ip = var.allowed_ssh_ip
}

module "s3" {
  source       = "../modules/s3"
  project_name = var.project_name
  environment  = var.environment
}

module "iam" {
  source        = "../modules/iam"
  project_name  = var.project_name
  environment   = var.environment
  s3_bucket_arn = module.s3.s3_bucket_arn
}

module "ecr" {
  source       = "../modules/ecr"
  project_name = var.project_name
  environment  = var.environment
  repositories = ["backend", "frontend"]
}

module "ec2" {
  source               = "../modules/ec2"
  project_name         = var.project_name
  environment          = var.environment
  instance_type        = var.instance_type
  root_volume_size     = var.root_volume_size
  swap_size_mb         = var.swap_size_mb
  key_name             = var.key_name
  security_group_id    = module.security_group.security_group_id
  subnet_id            = module.vpc.public_subnets[0]
  iam_instance_profile = module.iam.iam_instance_profile_name
  enable_eip           = var.enable_eip
  s3_backup_bucket     = module.s3.s3_bucket_id
}

