resource "aws_ecr_repository" "frontend" {
  name                 = "${var.project_name}/${var.environment}/frontend"
  image_tag_mutability = "IMMUTABLE"
  image_scanning_configuration { scan_on_push = true }
  encryption_configuration { encryption_type = "AES256" }
}
resource "aws_ecr_repository" "backend" {
  name                 = "${var.project_name}/${var.environment}/backend"
  image_tag_mutability = "IMMUTABLE"
  image_scanning_configuration { scan_on_push = true }
  encryption_configuration { encryption_type = "AES256" }
}
resource "aws_ecr_lifecycle_policy" "frontend" {
  repository = aws_ecr_repository.frontend.name
  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description = "Retain latest 20 tagged images"
      selection = { tagStatus = "any", countType = "imageCountMoreThan", countNumber = 20 }
      action = { type = "expire" }
    }]
  })
}
resource "aws_ecr_lifecycle_policy" "backend" {
  repository = aws_ecr_repository.backend.name
  policy = aws_ecr_lifecycle_policy.frontend.policy
}

resource "aws_ecr_repository" "database" {
  name                 = "${var.project_name}/${var.environment}/database"
  image_tag_mutability = "IMMUTABLE"
  image_scanning_configuration { scan_on_push = true }
  encryption_configuration { encryption_type = "AES256" }
}
resource "aws_ecr_lifecycle_policy" "database" {
  repository = aws_ecr_repository.database.name
  policy     = aws_ecr_lifecycle_policy.frontend.policy
}
