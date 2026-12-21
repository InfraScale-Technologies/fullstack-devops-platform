# Architecture and design rationale

## Request flow
Browser -> internet-facing Application Load Balancer -> Kubernetes Ingress -> frontend Service/Pods.
`/api` requests are routed by the ALB Ingress to the backend Service/Pods. The React app calls relative `/api` paths. Backend connects to PostgreSQL over the cluster network.

## AWS network
Two public subnets host ALB ENIs and the NAT Gateway. Two private subnets host EKS worker nodes. Public route table points to the Internet Gateway. Private route table points to one NAT Gateway in this development configuration.

## Availability and trade-offs
The VPC spans two AZs and the node group has two desired EC2 nodes. One NAT Gateway is a deliberate dev cost optimization but creates an AZ dependency and cross-AZ data charges. Production should use one NAT Gateway per AZ or an approved egress architecture.

## Database
The assignment calls for PostgreSQL in Kubernetes. The chart deploys a single-replica StatefulSet with a gp3 EBS PVC. This is not highly available PostgreSQL. Production should normally use Amazon RDS Multi-AZ or a properly operated HA PostgreSQL platform with tested backups, restores, replication and failover.
