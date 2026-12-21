# AWS Load Balancer Controller and ALB ingress

The Helm platform chart creates an ALB Ingress. It requires AWS Load Balancer Controller installed in the EKS cluster with IRSA and its documented IAM policy.

Follow the current official AWS EKS guide:
https://docs.aws.amazon.com/eks/latest/userguide/lbc-helm.html

High-level steps:
1. Confirm the cluster OIDC provider exists.
2. Create the controller IAM policy using the policy document/version linked by the official AWS guide.
3. Create a dedicated IAM role whose trust is restricted to `system:serviceaccount:kube-system:aws-load-balancer-controller`.
4. Install the controller chart from the official EKS chart repository with `clusterName`, `region`, `vpcId`, and service account role annotation.
5. Verify controller pods in `kube-system`.
6. Install `helm/platform` in namespace `fullstack`.
7. For TLS, request/validate an ACM certificate in the same AWS region, set `ingress.certificateArn` and `ingress.sslRedirect=true`, and configure DNS.

Do not attach AdministratorAccess to the controller. Use the exact IAM policy recommended for the controller version you install.

Terraform output `load_balancer_controller_role_arn` gives the service-account role ARN. Create the Kubernetes service account with that role annotation, or let Helm create it:
`--set serviceAccount.create=true --set serviceAccount.name=aws-load-balancer-controller --set serviceAccount.annotations."eks\\.amazonaws\\.com/role-arn"=<ROLE_ARN>`.
