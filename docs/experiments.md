# Hands-on experiments

Run these after deploying. Note what you observe — these are good interview talking points.

| # | Experiment | Command | What to observe |
|---|-----------|---------|-----------------|
| 1 | Self-healing | `kubectl delete pod -n sre-lab -l app=sre-lab --wait=false` | Deployment recreates pods; Service keeps routing to ready pods |
| 2 | Zero-downtime rollout | Change `APP_MESSAGE` in `k8s/01-configmap.yaml`, apply, then `kubectl rollout restart deployment/sre-lab -n sre-lab` | `maxUnavailable: 0` keeps old pods until new ones are ready |
| 3 | Rollback | `kubectl set image deployment/sre-lab sre-lab=sre-lab:bad -n sre-lab` then `kubectl rollout undo deployment/sre-lab -n sre-lab` | New pods stuck in `ErrImagePull`; old pods keep serving; undo restores |
| 4 | Autoscaling | `./scripts/load-test.sh 20000` and `kubectl get hpa -n sre-lab -w` | Replicas scale from 2 up to 5 as CPU rises |
| 5 | Readiness vs liveness | Break the probe path in the Deployment and apply | Readiness failure removes pod from endpoints; liveness failure restarts it |
| 6 | Resource limits | Set memory limit to `20Mi` and apply | Pods get `OOMKilled` → CrashLoopBackOff |
| 7 | SLO alert | `./scripts/load-test.sh` (sends ~10% errors) | `SreLabErrorBudgetFastBurn` fires in Prometheus → Alerts |
| 8 | Node failure | `docker stop sre-lab-worker` | Pods reschedule to the other worker; PDB keeps 1 pod available during drains |
