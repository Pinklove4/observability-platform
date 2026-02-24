# Observability Platform

## Overview

Centralized observability stack for cloud-native services running on Kubernetes. Provides metrics collection (Prometheus), log aggregation (Loki), dashboards (Grafana), and alerting with documented runbooks.

Designed for production use with sensible defaults, resource limits, and persistence placeholders. Works on managed Kubernetes (EKS, GKE, AKS) and local clusters (kind, minikube).

## Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           Kubernetes Cluster                            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐              │
│  │   Service A  │    │   Service B  │    │   Service N  │              │
│  │  /metrics    │    │  /metrics    │    │  /metrics    │              │
│  │  /health     │    │  /health     │    │  /health     │              │
│  └──────┬───────┘    └──────┬───────┘    └──────┬───────┘              │
│         │                   │                   │                       │
│         │ metrics           │ metrics           │ metrics               │
│         ▼                   ▼                   ▼                       │
│  ┌─────────────────────────────────────────────────────┐               │
│  │                    Prometheus                        │               │
│  │         (scrape, store, evaluate rules)              │               │
│  └──────────────────────┬──────────────────────────────┘               │
│                         │                                               │
│         ┌───────────────┼───────────────┐                              │
│         │               │               │                              │
│         ▼               │               ▼                              │
│  ┌─────────────┐        │        ┌─────────────┐                       │
│  │ Alertmanager│        │        │    Loki     │◄────── Promtail       │
│  │  (routing)  │        │        │   (logs)    │        (log agent)    │
│  └──────┬──────┘        │        └──────┬──────┘                       │
│         │               │               │                              │
│         │               ▼               │                              │
│         │        ┌─────────────┐        │                              │
│         │        │   Grafana   │◄───────┘                              │
│         │        │ (dashboards)│                                       │
│         │        └─────────────┘                                       │
│         │                                                              │
│         ▼                                                              │
│  ┌─────────────────────────────────────────────────────┐               │
│  │  Alerts → Slack/PagerDuty/Email → Runbooks          │               │
│  └─────────────────────────────────────────────────────┘               │
└─────────────────────────────────────────────────────────────────────────┘
```

## Quickstart

```bash
# Create namespace and deploy stack
./scripts/install.sh

# Port-forward to access UIs
./scripts/port-forward.sh

# Access Grafana at http://localhost:3000 (admin / <see secret>)
# Access Prometheus at http://localhost:9090
```

## Repository Layout

```
observability-platform/
├── README.md
├── docs/                    # Operational documentation
│   ├── overview.md
│   ├── alerting.md
│   ├── runbooks.md
│   └── dashboards.md
├── deploy/k8s/              # Kubernetes manifests
│   ├── namespaces/
│   ├── prometheus/
│   ├── grafana/
│   ├── loki/
│   └── agents/
├── dashboards/              # Grafana dashboard JSON
├── alerts/                  # Prometheus alert rules
├── alertmanager/            # Alertmanager configuration
├── examples/                # Sample service integration
│   └── sample-service/
└── scripts/                 # Operational scripts
```

## Operational Notes

### Secrets

- **Grafana admin password**: Stored in `grafana-secret`. Update value in `deploy/k8s/grafana/secret.yaml` before deployment.
- **Alertmanager receivers**: Configure Slack/PagerDuty tokens in `alertmanager/alertmanager.yaml`.

### Persistence

All PVC manifests use `<CHANGE_ME>` for `storageClassName`. Update based on your environment:
- **AWS EKS**: `gp3`, `gp2`
- **GKE**: `standard`, `premium-rwo`
- **AKS**: `managed-premium`, `default`
- **Local (kind/minikube)**: `standard` or remove storageClassName

### Namespaces

All components deploy to `observability` namespace. NetworkPolicies restrict traffic to within-namespace communication plus ingress from monitored workloads.

### Resource Allocation

Default requests/limits are conservative for local testing. Scale appropriately for production:
- Prometheus: 2Gi memory minimum for production
- Loki: Adjust based on log volume
- Grafana: 256Mi sufficient for most cases

## Roadmap

- [ ] Add Tempo for distributed tracing
- [ ] Integrate with external secret managers (Vault, AWS Secrets Manager)
- [ ] Add Prometheus Operator CRDs for ServiceMonitor/PodMonitor
- [ ] Multi-cluster federation support
- [ ] SLO/error budget dashboards
