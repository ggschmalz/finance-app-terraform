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

resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# ==========================================
# Bucket S3 para Evidências e Relatórios E2E
# ==========================================
resource "aws_s3_bucket" "test_reports" {
  bucket        = "${var.project_name}-${var.environment}-reports-${random_string.suffix.result}"
  force_destroy = true

  tags = {
    Name        = "${var.project_name}-${var.environment}-test-reports"
    Environment = var.environment
    Project     = var.project_name
    Purpose     = "Playwright-Self-Healing-Telemetry"
  }
}

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.test_reports.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "encryption" {
  bucket = aws_s3_bucket.test_reports.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "public_access_block" {
  bucket                  = aws_s3_bucket.test_reports.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Expiração de artefatos de testes após 30 dias para controle de custos
resource "aws_s3_bucket_lifecycle_configuration" "cleanup" {
  bucket = aws_s3_bucket.test_reports.id

  rule {
    id     = "expire-old-test-reports"
    status = "Enabled"

    expiration {
      days = 30
    }
  }
}
