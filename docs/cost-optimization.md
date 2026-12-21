# Cost optimization guide

## Cost drivers
EKS control plane hourly fee, EC2 worker instances, NAT Gateway hourly + per-GB processing, ALB hourly + capacity units, EBS volumes/snapshots, ECR storage, CloudWatch logs/metrics and data transfer.

## Choices in this lab
- One NAT Gateway for dev rather than one per AZ. This reduces fixed hourly spend but is not AZ-resilient.
- Small managed node group, two `t3.medium` nodes by default to make scheduling and multi-replica deployments practical. Validate workload sizing and instance quotas first.
- ECR lifecycle policies retain only a bounded image history.
- gp3 EBS PVC with a small initial size.
- Resource requests/limits are set on application pods.
- Use AWS Budgets, Cost Explorer and billing alarms.
- Destroy the environment when not actively demonstrating it.

## Production trade-offs
Do not use Spot for stateful PostgreSQL. Spot can be appropriate for stateless, interruption-tolerant worker capacity when capacity fallback and graceful termination are configured. Production NAT should generally be per AZ. Production database should generally use managed RDS Multi-AZ for this assignment's architecture evolution.

## Before applying
Review the Terraform plan. The default topology is not a <$50/month guarantee; EKS, NAT and ALB have material fixed costs. Get budget approval before apply. Budget notifications do not cap spending.
