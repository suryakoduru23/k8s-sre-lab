#!/usr/bin/env bash
# Builds the image, loads it into kind and deploys.
# Usage: ./scripts/deploy.sh [manifests|helm]
set -euo pipefail
MODE="${1:-manifests}"
TAG="1.0.0"

docker build -t "sre-lab:${TAG}" .
kind load docker-image "sre-lab:${TAG}" --name sre-lab

if [[ "$MODE" == "helm" ]]; then
  helm upgrade --install sre-lab ./helm/sre-lab \
    --namespace sre-lab --create-namespace \
    --set image.tag="${TAG}"
else
  kubectl apply -f k8s/
fi

kubectl rollout status deployment/sre-lab -n sre-lab --timeout=120s
kubectl get pods,svc,ingress,hpa -n sre-lab
echo ">> Try: curl -H 'Host: sre-lab.localhost' http://localhost/"
