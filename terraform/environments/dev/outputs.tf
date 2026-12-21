output "cluster_name" { value = aws_eks_cluster.this.name }
output "cluster_endpoint" { value = aws_eks_cluster.this.endpoint }
output "region" { value = var.aws_region }
output "vpc_id" { value = aws_vpc.this.id }
output "private_subnet_ids" { value = aws_subnet.private[*].id }
output "public_subnet_ids" { value = aws_subnet.public[*].id }
output "ecr_frontend_url" { value = aws_ecr_repository.frontend.repository_url }
output "ecr_backend_url" { value = aws_ecr_repository.backend.repository_url }
output "github_actions_role_arn" {
  value = try(aws_iam_role.github_actions[0].arn, null)
}

output "ecr_database_url" { value = aws_ecr_repository.database.repository_url }
output "load_balancer_controller_role_arn" { value = aws_iam_role.load_balancer_controller.arn }
