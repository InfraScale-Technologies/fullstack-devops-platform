# Troubleshooting

## AWS CLI AccessDenied
Confirm the active profile with `aws sts get-caller-identity`; check IAM Identity Center assignment and permission set. Do not work around by using root credentials.

## Terraform backend init fails
Confirm the S3 state bucket exists in the configured region, the backend.hcl bucket name matches, and the identity has S3 read/write and lockfile permissions.

## EKS nodes NotReady
Check node group status in AWS, subnet routes/NAT, node IAM policies, EC2 capacity and cluster security group connectivity.

## Pods ImagePullBackOff
Check image URI/tag, ECR repository policy and worker node ECR read role, then `kubectl describe pod`.

## PVC Pending
Check EBS CSI add-on status, controller logs, StorageClass `gp3`, IAM role and AZ topology. EBS volumes are AZ-scoped.

## Backend CrashLoopBackOff
Check `kubectl logs deployment/backend -n fullstack`, Secret keys, PostgreSQL readiness, service DNS and DB settings.

## ALB not created
Confirm AWS Load Balancer Controller is running and has the documented IAM policy/IRSA role. Inspect controller logs and ingress events.

## Helm rollback
`helm history <release> -n fullstack` then `helm rollback <release> <revision> -n fullstack`.
