#!/usr/bin/env bash
set -euo pipefail
: "${CLUSTER_NAME:?Set CLUSTER_NAME}"
: "${AWS_REGION:=us-east-1}"
aws eks update-kubeconfig --region "$AWS_REGION" --name "$CLUSTER_NAME"
kubectl get nodes
