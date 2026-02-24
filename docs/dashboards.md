# Dashboards

## Available Dashboards

| Dashboard | File | Purpose |
|-----------|------|---------|
| API Service Overview | `api-service-overview.json` | Request rate, latency, error rate for API services |
| K8s Cluster Overview | `k8s-cluster-overview.json` | Node resources, pod status, namespace utilization |

## API Service Overview

**Location**: Dashboards → API Service Overview

### Panels

| Panel | Description | Source |
|-------|-------------|--------|
| Request Rate | Requests per second by service | `rate(http_requests_total[5m])` |
| Error Rate | 5xx responses as percentage | `rate(http_requests_total{status=~"5.."}[5m])` |
| P50/P95/P99 Latency | Response time percentiles | `histogram_quantile()` |
| Active Connections | Current open connections | `http_connections_active` |

### Variables

- `namespace`: Filter by Kubernetes namespace
- `service`: Filter by service name
- `interval`: Aggregation interval (default: 5m)

### Usage

1. Select namespace from dropdown
2. Select service(s) to compare
3. Adjust time range as needed
4. Drill down by clicking panel titles

## K8s Cluster Overview

**Location**: Dashboards → K8s Cluster Overview

### Panels

| Panel | Description | Source |
|-------|-------------|--------|
| Node CPU Usage | CPU utilization per node | `node_cpu_seconds_total` |
| Node Memory Usage | Memory utilization per node | `node_memory_*` |
| Pod Status | Running/Pending/Failed counts | `kube_pod_status_phase` |
| Container Restarts | Restart count by namespace | `kube_pod_container_status_restarts_total` |
| PVC Usage | Persistent volume utilization | `kubelet_volume_stats_*` |

### Variables

- `cluster`: Multi-cluster selector (if federated)
- `namespace`: Filter by namespace
- `node`: Filter by specific node

## Provisioning

Dashboards are automatically provisioned from `/dashboards/*.json` via Grafana provisioning.

To add a new dashboard:

1. Export dashboard JSON from Grafana UI
2. Remove `id` field (set to `null`)
3. Save to `/dashboards/<name>.json`
4. Restart Grafana or trigger provisioning reload

## Custom Dashboards

Create dashboards in Grafana UI. For persistence:

1. Export as JSON
2. Commit to `/dashboards/`
3. Dashboards in provisioned folder are read-only in UI

For editable dashboards, create in a non-provisioned folder.
