# Alerting Reference

## Alert Sources

Alerts are defined in `/alerts/` and loaded into Prometheus via ConfigMap.

| File | Scope |
|------|-------|
| `api-alerts.yaml` | Application-level alerts (latency, errors) |
| `platform-alerts.yaml` | Infrastructure alerts (pod crashes, targets down) |

## Active Alerts

### Application Alerts

| Alert | Severity | Description | Runbook |
|-------|----------|-------------|---------|
| `HighErrorRate` | critical | Error rate exceeds threshold | [Runbook: HighErrorRate](runbooks.md#higherrorrate) |
| `HighLatencyP95` | warning | P95 latency above SLO | [Runbook: HighLatencyP95](runbooks.md#highlatencyp95) |

### Platform Alerts

| Alert | Severity | Description | Runbook |
|-------|----------|-------------|---------|
| `PodCrashLooping` | critical | Pod restarting repeatedly | [Runbook: PodCrashLooping](runbooks.md#podcrashlooping) |
| `TargetDown` | warning | Prometheus scrape target unreachable | [Runbook: TargetDown](runbooks.md#targetdown) |
| `PrometheusConfigReloadFailed` | warning | Prometheus failed to reload config | [Runbook: PrometheusConfigReloadFailed](runbooks.md#prometheusconfigreloadfailed) |

## Alert Routing

Configured in `/alertmanager/alertmanager.yaml`.

| Severity | Route |
|----------|-------|
| `critical` | PagerDuty + Slack #incidents |
| `warning` | Slack #alerts |
| `info` | Slack #alerts (grouped, delayed) |

## Silencing Alerts

Access Alertmanager UI or use amtool:

```bash
# Silence by alert name
amtool silence add alertname="HighErrorRate" --duration=2h --comment="Investigating"

# Silence by label match
amtool silence add service="api" env="staging" --duration=1h
```

## Adding New Alerts

1. Add rule to appropriate file in `/alerts/`
2. Include `runbook_url` annotation pointing to runbooks.md section
3. Apply changes: `kubectl apply -f alerts/`
4. Verify in Prometheus UI: Status → Rules
