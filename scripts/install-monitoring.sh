#!/usr/bin/env bash
# Installs Prometheus + Grafana (kube-prometheus-stack) and the app's ServiceMonitor + SLO alerts.
set -euo pipefail

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring --create-namespace

kubectl apply -f monitoring/

echo ">> Grafana:    kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80"
echo ">> Prometheus: kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-prometheus 9090"
echo ">> Grafana admin password:"
echo "   kubectl get secret -n monitoring monitoring-grafana -o jsonpath='{.data.admin-password}' | base64 -d"
