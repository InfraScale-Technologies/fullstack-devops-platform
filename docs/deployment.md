# Deployment and validation

## Local
```bash
cp .env.example .env
# Set POSTGRES_PASSWORD in .env
docker compose up --build
curl http://localhost:8080/api/health
```

## ECR manual push
```bash
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REGION=us-east-1
FRONTEND_REPO=<frontend ECR URI>
BACKEND_REPO=<backend ECR URI>\nDATABASE_REPO=<database ECR URI>
TAG=$(git rev-parse --short HEAD)
aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com"
docker build -t "$FRONTEND_REPO:$TAG" ./frontend
docker build -t "$BACKEND_REPO:$TAG" ./backend\ndocker build -t "$DATABASE_REPO:$TAG" ./database
docker push "$FRONTEND_REPO:$TAG"
docker push "$BACKEND_REPO:$TAG"\ndocker push "$DATABASE_REPO:$TAG"
```

## Kubernetes
```bash
kubectl get nodes
kubectl get pods -A
kubectl create namespace fullstack
kubectl -n fullstack create secret generic postgres-secret \
  --from-literal=POSTGRES_USER=appuser \
  --from-literal=POSTGRES_PASSWORD='REPLACE-ME' \
  --from-literal=POSTGRES_DB=appdb
helm lint ./helm/postgresql
helm lint ./helm/backend
helm lint ./helm/frontend
helm lint ./helm/platform
```

Deploy charts using the commands in the root README. Check `kubectl describe pod`, `kubectl logs`, `kubectl get events` and `helm history` when troubleshooting.
