module "ecr" {
  source  = "terraform-aws-modules/ecr/aws"
  version = "~> 2.0"

  for_each = toset(var.repositories)

  repository_name                 = "${var.project_name}-${each.value}"
  repository_image_tag_mutability = "MUTABLE"

  repository_lifecycle_policy = jsonencode({
    rules = [{
      rulePriority = 1,
      description  = "Manter apenas as ultimas 10 imagens para controle de custos",
      selection = {
        tagStatus   = "any",
        countType   = "imageCountMoreThan",
        countNumber = 10
      },
      action = {
        type = "expire"
      }
    }]
  })

  tags = {
    Project     = var.project_name
    Component   = each.value
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

