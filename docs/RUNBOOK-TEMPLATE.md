# Runbook: <Service Name>

## Service Overview
What this service does, who owns it, and what depends on it.

## On-Call Owner
- Primary: <team/rotation>
- Escalation path: <who to page after 15 min unacknowledged>

## Health Checks
- Endpoint: `/healthz`
- Dashboard: <link>
- Key metrics: latency p99, error rate, queue depth

## Alerting
- Alert source: <PagerDuty / Alertmanager / etc.>
- Config: `alerts.yaml` in this directory
- Thresholds and what each alert means

## Common Failure Modes
| Symptom | Likely Cause | First Action |
|---|---|---|
| 5xx spike | Downstream dependency down | Check <dependency> status page |
| Latency spike | DB connection pool exhausted | Check connection pool metrics |

## Rollback Plan
- How to roll back: `kubectl rollout undo deployment/<name>`
- How to verify rollback succeeded
- Who to notify after rollback

## Deployment
- Pipeline: <link to CI/CD>
- Approval required: <yes/no, based on risk tier>
