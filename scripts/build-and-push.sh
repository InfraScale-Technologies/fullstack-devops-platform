#!/usr/bin/env bash
set -euo pipefail
: "${AWS_ACCOUNT_ID:?Set AWS_ACCOUNT_ID}"
: "${AWS_REGION:=us-east-1}"
: "${ECR_FRONTEND:?Set ECR_FRONTEND repository URI}"
: "${ECR_BACKEND:?Set ECR_BACKEND repository URI}"
TAG="${IMAGE_TAG:-$(git rev-parse --short HEAD)}"

aws ecr get-login-password --region "$AWS_REGION" |
  docker login --username AWS --password-stdin "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"

docker build -t "${ECR_FRONTEND}:${TAG}" ./frontend
docker build -t "${ECR_BACKEND}:${TAG}" ./backend
docker push "${ECR_FRONTEND}:${TAG}"
docker push "${ECR_BACKEND}:${TAG}"
echo "Published image tag: $TAG"
