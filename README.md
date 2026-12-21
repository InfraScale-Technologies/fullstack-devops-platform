# Full Stack DevOps Platform on AWS

A reference implementation of a React frontend, Node.js REST API and PostgreSQL database deployed to Amazon EKS using Terraform, Docker multi-stage builds, Helm and GitHub Actions.

> **Important:** This is a complete, deployable learning/reference project, not a turnkey production certification. Review IAM policies, network exposure, backup/restore, TLS, secrets rotation, quotas and costs before production use. Never commit real credentials or Terraform state.

## Architecture

- AWS region: `us-east-1` by default.
- VPC across two Availability Zones.
- Public subnets for internet-facing ALB; private subnets for EKS managed nodes.
- One NAT Gateway in the development environment to reduce fixed costs (single-AZ dependency).
- Amazon EKS managed node group on EC2.
- Three private ECR repositories: frontend, backend and database.
- GitHub Actions OIDC role for CI/CD (no long-lived AWS keys in GitHub).
- Helm charts for frontend, backend and PostgreSQL.
- PostgreSQL StatefulSet with EBS-backed PVC using the EBS CSI driver.
- AWS Load Balancer Controller and ALB Ingress.

## Repository layout

```text
frontend/                 React app, Nginx and multi-stage Dockerfile
backend/                  Express API, PostgreSQL access and multi-stage Dockerfile
database/                 PostgreSQL initialization and image
terraform/environments/dev/
                          VPC, EKS, ECR, IAM, OIDC and outputs
helm/                     frontend, backend, postgresql and platform charts
.github/workflows/        CI, infrastructure and deployment workflows
scripts/                  bootstrap, kubeconfig and addon helpers
docs/                     architecture, operations, cost and security notes
```

## Prerequisites

- AWS account in `us-east-1`.
- AWS CLI v2, Terraform >= 1.10, Docker Desktop, Node.js 20+, Git, kubectl, Helm 3, eksctl (optional).
- GitHub repository and permission to configure repository secrets/variables.
- A registered domain and ACM certificate are optional; ALB can initially use HTTP for a lab. Do not expose a production app without TLS.

## 1. Local application test

```bash
cp .env.example .env
# Edit .env and set a strong POSTGRES_PASSWORD.
docker compose up --build
```

Open `http://localhost:8080`. API health: `http://localhost:8080/api/health`.
Create/list tasks in the UI. Stop with `docker compose down`; use `docker compose down -v` only when you intentionally want to delete local database data.

## 2. AWS authentication

Prefer IAM Identity Center / temporary credentials:

```bash
aws configure sso
aws sso login --profile fullstack-dev
export AWS_PROFILE=fullstack-dev
export AWS_DEFAULT_REGION=us-east-1
aws sts get-caller-identity
```

Use a dedicated provisioning identity with only the permissions required to create the resources in this repository. Do not use root credentials. Initial Terraform provisioning requires permissions to create VPC, EC2, EKS, IAM roles/policies, ECR, S3 and related resources.

## 3. Bootstrap Terraform remote state

The backend bucket must exist before `terraform init`. From Git Bash:

```bash
export AWS_PROFILE=fullstack-dev
export AWS_DEFAULT_REGION=us-east-1
export TF_STATE_BUCKET="REPLACE-WITH-GLOBALLY-UNIQUE-BUCKET-NAME"
./scripts/bootstrap-state.sh
```

The script enables versioning, encryption and public-access blocking. S3 native state locking (`use_lockfile`) is used; no DynamoDB table is required. Keep the bucket in the same account/region and restrict access.

Create a backend config file:

```bash
cp terraform/environments/dev/backend.hcl.example terraform/environments/dev/backend.hcl
# Edit bucket to the bucket created above.
```

`backend.hcl` is ignored by Git.

## 4. Configure Terraform

```bash
cd terraform/environments/dev
cp terraform.tfvars.example terraform.tfvars
# Edit project_name and github_org/github_repo.
terraform init -backend-config=backend.hcl
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

The default development settings create two small EC2 worker nodes and one NAT Gateway. EKS, NAT Gateway, ALB, EC2 and EBS are chargeable. Read `docs/cost-optimization.md` before applying. `terraform.tfvars` is ignored and must not be committed.

After apply, note outputs:

```bash
terraform output
```

## 5. Configure kubectl and install AWS add-ons

```bash
aws eks update-kubeconfig --region us-east-1 --name "$(terraform -chdir=terraform/environments/dev output -raw cluster_name)"
kubectl get nodes
```

Install the EBS CSI driver (Terraform creates its IAM role and EKS add-on):

```bash
aws eks describe-addon --cluster-name "$(terraform -chdir=terraform/environments/dev output -raw cluster_name)" --addon-name aws-ebs-csi-driver --region us-east-1
```

Install AWS Load Balancer Controller using the official AWS instructions for the controller version compatible with your EKS version. The Terraform stack creates a dedicated OIDC provider, IAM role and policy attachment placeholder is documented in `docs/ingress.md`. Do not install the controller with broad administrator permissions.

## 6. Deploy with Helm

Create namespace and database secret. Supply a unique password securely; do not put it in Git:

```bash
kubectl create namespace fullstack
kubectl -n fullstack create secret generic postgres-secret \
  --from-literal=POSTGRES_USER=appuser \
  --from-literal=POSTGRES_PASSWORD='REPLACE-WITH-STRONG-PASSWORD' \
  --from-literal=POSTGRES_DB=appdb
```

Get ECR URLs from Terraform:

```bash
terraform -chdir=terraform/environments/dev output
```

Authenticate Docker to ECR and build/push the images as described in `docs/deployment.md`, then:

```bash
helm upgrade --install postgresql ./helm/postgresql -n fullstack \
  --set image.repository=postgres \
  --set image.tag=16-alpine

helm upgrade --install backend ./helm/backend -n fullstack \
  --set image.repository=YOUR_BACKEND_ECR_URI \
  --set image.tag=YOUR_IMAGE_TAG

helm upgrade --install frontend ./helm/frontend -n fullstack \
  --set image.repository=YOUR_FRONTEND_ECR_URI \
  --set image.tag=YOUR_IMAGE_TAG

helm upgrade --install platform ./helm/platform -n fullstack
```

For actual ECR pull access, the worker node IAM role needs ECR read permissions (the managed node group role includes the standard EKS worker and ECR read policies).

## 7. GitHub Actions

Configure repository **Variables**:
- `AWS_REGION` = `us-east-1`
- `EKS_CLUSTER_NAME` = Terraform `cluster_name` output
- `ECR_FRONTEND` = frontend repository URI output
- `ECR_BACKEND` = backend repository URI output\n- `ECR_DATABASE` = database repository URI output
- `GITHUB_OIDC_ROLE_ARN` = Terraform `github_actions_role_arn` output\n- `ECR_DATABASE` = database repository URI output\n- `EKS_API_ALLOWED_CIDRS` = trusted public IP CIDR(s), e.g. `x.x.x.x/32`\n- `TF_STATE_BUCKET` = Terraform state bucket name

Configure repository **Secrets**:
- `POSTGRES_PASSWORD` = strong database password
- `POSTGRES_USER` = `appuser`
- `POSTGRES_DB` = `appdb`

The workflow assumes the IAM role using GitHub OIDC. Restrict the Terraform trust policy to your exact `owner/repository` and branch. The first Terraform apply is performed locally with your provisioning identity; later infrastructure updates can run through the workflow after configuring GitHub variables and role trust. The example GitHub role includes broad service-level infrastructure permissions so the lab workflow can apply the stack; this is powerful. For production, split plan/apply and deployment roles, scope resource ARNs/actions, and require protected environment approval.

## 8. Cleanup

To avoid ongoing charges, uninstall Helm releases and destroy Terraform resources when finished:

```bash
helm uninstall platform -n fullstack || true
helm uninstall frontend -n fullstack || true
helm uninstall backend -n fullstack || true
helm uninstall postgresql -n fullstack || true
kubectl delete namespace fullstack --wait=true
terraform -chdir=terraform/environments/dev destroy
```

The S3 state bucket is intentionally not destroyed automatically. Delete it only after confirming the infrastructure is gone and state is no longer required.

## Validation

```bash
kubectl get nodes
kubectl get pods -n fullstack
kubectl get svc,ingress -n fullstack
helm list -n fullstack
kubectl rollout status deployment/frontend -n fullstack
kubectl rollout status deployment/backend -n fullstack
```

See `docs/` for architecture, security, cost and troubleshooting notes.
