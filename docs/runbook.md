# sre-lab Runbook

**Service:** sre-lab (Flask API) · **Namespace:** `sre-lab`
**SLO:** 99.5% of requests succeed (non-5xx) over 30 days · p95 latency < 300 ms

## Quick checks

```bash
kubectl get pods -n sre-lab -o wide
kubectl describe deployment sre-lab -n sre-lab
kubectl logs -n sre-lab -l app=sre-lab --tail=100
kubectl get events -n sre-lab --sort-by=.lastTimestamp | tail -20
kubectl top pods -n sre-lab
```

## High error rate

Alert: `SreLabErrorBudgetFastBurn`

1. Check which path is failing in Prometheus:
   `sum(rate(http_requests_total{namespace="sre-lab",status=~"5.."}[5m])) by (path)`
2. Check recent rollouts: `kubectl rollout history deployment/sre-lab -n sre-lab`
3. If a bad release caused it, roll back:
   `kubectl rollout undo deployment/sre-lab -n sre-lab` (or `helm rollback sre-lab -n sre-lab`)
4. Check pod logs for stack traces.
5. Write a blameless post-mortem (template below).

## High latency

Alert: `SreLabHighLatency`

1. Check CPU throttling / resource usage: `kubectl top pods -n sre-lab`
2. Check whether HPA is at max: `kubectl get hpa -n sre-lab`
3. If at max replicas, raise `maxReplicas` or CPU limits and redeploy.

## Pod in CrashLoopBackOff

1. `kubectl describe pod <pod> -n sre-lab` → look at *Last State* and *Events*
2. `kubectl logs <pod> -n sre-lab --previous`
3. Common causes: bad config in ConfigMap, failing liveness probe, OOMKilled (raise memory limit).

## Pod stuck in Pending

1. `kubectl describe pod <pod> -n sre-lab` → check scheduling events
2. Usually insufficient CPU/memory on nodes or an unschedulable node: `kubectl describe nodes`

## Ingress returns 404 / 503

1. `kubectl get ingress -n sre-lab` and confirm the host header matches `sre-lab.localhost`
2. `kubectl get endpoints sre-lab -n sre-lab` → empty means no ready pods (readiness probe failing)
3. Check the controller: `kubectl logs -n ingress-nginx -l app.kubernetes.io/component=controller`

---

## Post-mortem template (blameless)

- **Summary:** what happened, in one or two sentences
- **Impact:** users affected, duration, error budget consumed
- **Timeline:** detection → mitigation → resolution
- **Root cause:**
- **What went well / what didn't:**
- **Action items:** owner + due date
