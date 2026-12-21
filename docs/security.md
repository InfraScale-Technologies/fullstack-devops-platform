# Security checklist

- Use IAM Identity Center or temporary credentials for human access; do not use root for daily work.
- GitHub Actions uses OIDC; restrict trust to exact repository and branch.
- Do not commit `.env`, `terraform.tfvars`, backend config, credentials or Terraform state.
- Restrict EKS public endpoint CIDRs to a known office/VPN range for production; the example allows all IPv4 for initial lab access and must be tightened.
- Use AWS Secrets Manager or an approved external secrets solution for production; Kubernetes Secret values are base64 encoded, not encrypted by base64. Enable EKS secret encryption and KMS as required.
- Keep nodes in private subnets; only ALB is internet-facing.
- Use least-privilege IAM and Kubernetes RBAC.
- Add TLS with ACM and redirect HTTP to HTTPS before production.
- Pin actions and container images to reviewed versions/digests in production.
- Scan images, patch base images and enforce vulnerability remediation.

## GitHub infrastructure role
The sample OIDC role is powerful because the Terraform workflow creates networking, EKS and IAM resources. Treat it as a lab-only role. In production, use separate roles for Terraform plan/apply and application deployment, scope actions/resources, require protected environment approvals and prevent untrusted pull requests from assuming the role.
