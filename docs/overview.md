# Observability Platform Overview

## Components

| Component | Version | Purpose |
|-----------|---------|---------|
| Prometheus | 2.48+ | Metrics collection, storage, alerting rules |
| Grafana | 10.x | Dashboards, visualization, alerting UI |
| Loki | 2.9+ | Log aggregation and querying |
| Promtail | 2.9+ | Log collection agent (DaemonSet) |
| Alertmanager | 0.26+ | Alert routing, deduplication, silencing |

## Assumptions

- Kubernetes 1.25+ with RBAC enabled
- Cluster has a default StorageClass (or you will configure one)
- kubectl configured with cluster access
- Services expose Prometheus-format metrics at `/metrics`
- Services implement `/health` or `/healthz` for probes

## Supported Cluster Types

| Environment | Notes |
|-------------|-------|
| **AWS EKS** | Use `gp3` StorageClass, configure IAM for service accounts if needed |
| **GKE** | Use `standard` or `premium-rwo` StorageClass |
| **AKS** | Use `managed-premium` or `default` StorageClass |
| **kind** | Use `standard` StorageClass, reduce resource requests |
| **minikube** | Enable storage addon: `minikube addons enable storage-provisioner` |

## Data Retention

| Component | Default Retention | Configuration |
|-----------|-------------------|---------------|
| Prometheus | 15 days | `--storage.tsdb.retention.time` in deployment |
| Loki | 168 hours (7 days) | `retention_period` in loki config |
| Grafana | N/A | Dashboard state persisted to PVC |

## Network Requirements

- Prometheus needs to reach all pods with `prometheus.io/scrape: "true"` annotation
- Promtail needs access to node `/var/log` paths
- Grafana needs egress to Prometheus and Loki services
- Alertmanager needs egress to notification endpoints (Slack, PagerDuty, SMTP)

## Security Considerations

- Grafana admin password must be changed before production deployment
- Consider enabling Grafana SSO/OAuth for production
- NetworkPolicies restrict cross-namespace traffic
- Prometheus metrics may contain sensitive labels—configure appropriate RBAC
