variable "aws_region" {
  type = string
  default = "us-east-1"
}
variable "project_name" {
  type = string
  default = "fullstack-platform"
}
variable "environment" {
  type = string
  default = "dev"
}
variable "vpc_cidr" {
  type = string
  default = "10.40.0.0/16"
}
variable "private_subnet_cidrs" {
  type = list(string)
  default = ["10.40.1.0/24", "10.40.2.0/24"]
}
variable "public_subnet_cidrs" {
  type = list(string)
  default = ["10.40.101.0/24", "10.40.102.0/24"]
}
variable "cluster_version" {
  type    = string
  default = "1.34"
}
variable "node_instance_types" {
  type = list(string)
  default = ["t3.medium"]
}
variable "node_desired_size" {
  type = number
  default = 2
}
variable "node_min_size" {
  type = number
  default = 2
}
variable "node_max_size" {
  type = number
  default = 3
}
variable "github_org" {
  type        = string
  description = "GitHub owner/organization. Set in terraform.tfvars."
}
variable "github_repo" {
  type        = string
  description = "GitHub repository name. Set in terraform.tfvars."
}
variable "github_branch" {
  type = string
  default = "main"
}
variable "enable_github_oidc_role" {
  type = bool
  default = true
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "Restrict EKS public API access to trusted IPv4 CIDRs; set your current public IP /32."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
