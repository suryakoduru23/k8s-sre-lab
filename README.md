# k8s-sre-lab

![CI](https://github.com/suryakoduru23/k8s-sre-lab/actions/workflows/ci.yml/badge.svg)

A hands-on lab for learning **Kubernetes** and **Site Reliability Engineering** practices: a small Python service deployed to a local multi-node cluster with Helm, monitored with Prometheus/Grafana, and protected by SLO-based alerts.

## What's inside

| Area | What it covers |
|------|----------------|
| **App** (`app/`) | Flask API with `/healthz`, `/readyz`, `/metrics` (Prometheus), `/fail` (error injection) + Pytest tests |
| **Container** (`Dockerfile`) | Slim Python image, non-root user, gunicorn |
| **Kubernetes** (`k8s/`) | Namespace, ConfigMap, Deployment (probes, resource limits, rolling update, security context), Service, Ingress, HPA, PodDisruptionBudget |
| **Helm** (`helm/sre-lab/`) | Same app packaged as a parameterised chart |
| **Observability** (`monitoring/`) | ServiceMonitor, SLI recording rules, multi-window burn-rate SLO alert, latency alert |
| **CI/CD** (`.github/workflows/`) | Unit tests → Helm lint + kubeconform → deploy to kind → smoke test |
| **Operations** (`docs/`) | Runbook, blameless post-mortem template, failure experiments |

## Architecture

```
            curl / browser
                  │  Host: sre-lab.localhost
                  ▼
        ┌──────────────────┐
        │  ingress-nginx   │
        └────────┬─────────┘
                 ▼
        ┌──────────────────┐        ┌──────────────┐
        │ Service sre-lab  │◄───────│  Prometheus  │──► Grafana
        └────────┬─────────┘ scrape └──────────────┘
          ┌──────┴──────┐   /metrics       │
          ▼             ▼                  ▼
       Pod (app)     Pod (app)      SLO alerts (PrometheusRule)
          ▲             ▲
          └── HPA scales 2 → 5 on CPU
```

## Prerequisites

[Docker](https://docs.docker.com/get-docker/), [kind](https://kind.sigs.k8s.io/), [kubectl](https://kubernetes.io/docs/tasks/tools/), [Helm](https://helm.sh/docs/intro/install/)

## Quick start

```bash
# 1. Create a 3-node kind cluster with ingress-nginx and metrics-server
./scripts/setup-cluster.sh

# 2. Build, load and deploy (plain manifests)
./scripts/deploy.sh            # or: ./scripts/deploy.sh helm

# 3. Test it
curl -H 'Host: sre-lab.localhost' http://localhost/

# 4. Install Prometheus + Grafana and the SLO alerts
./scripts/install-monitoring.sh

# 5. Generate traffic (with ~10% errors)
./scripts/load-test.sh

# 6. Clean up
./scripts/cleanup.sh
```

## Run the app locally (no Kubernetes)

```bash
cd app
pip install -r requirements.txt
pytest -q
python app.py        # http://localhost:8080
```

## SLOs

| SLI | Target | Alert |
|-----|--------|-------|
| Availability (non-5xx / total requests) | 99.5% over 30 days | Fast burn: error ratio > 14.4× budget on 1h **and** 5m windows |
| Latency (p95) | < 300 ms | p95 > 300 ms for 10 minutes |

## Experiments

See [`docs/experiments.md`](docs/experiments.md): self-healing, rolling updates, rollbacks, autoscaling, probe failures, OOMKills, SLO alerts and node failure.

## What I learned

- Core Kubernetes objects and how Deployments, Services and Ingress route traffic to healthy pods
- The difference between liveness and readiness probes, and why resource requests/limits matter
- Packaging an app with Helm and templating config per environment
- Exposing Prometheus metrics, defining SLIs/SLOs and alerting on error-budget burn rate
- Writing runbooks and debugging common failures (CrashLoopBackOff, Pending, OOMKilled, 503s)

## Roadmap

- [ ] Deploy to a managed cluster (EKS or GKE) with Terraform
- [ ] GitOps deployment with ArgoCD
- [ ] Grafana dashboard as code
- [ ] Distributed tracing with OpenTelemetry
