resource "aws_ecr_repository" "retail" {
  for_each = toset([
    "ui",
    "catalog",
    "cart",
    "orders",
    "checkout"
  ])

  name                 = "retail-${each.key}"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  force_delete = true

  tags = {
    Project = var.project_name
  }
}

output "ecr_repository_urls" {
  value = {
    for name, repo in aws_ecr_repository.retail :
    name => repo.repository_url
  }
}
