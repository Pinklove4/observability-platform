# Sample Service Integration

Example configuration for integrating a service with the observability platform.

## Requirements

Your service must expose:
- `GET /health` - Health check endpoint (returns 200 OK when healthy)
- `GET /metrics` - Prometheus metrics endpoint

## Metrics Format

Use standard Prometheus client libraries:
- Go: `github.com/prometheus/client_golang`
- Python: `prometheus-client`
- Node.js: `prom-client`
- Java: `micrometer` or `simpleclient`

### Recommended Metrics

```
# Request counter
http_requests_total{method="GET", status="200", path="/api/v1/users"}

# Request duration histogram
http_request_duration_seconds_bucket{method="GET", path="/api/v1/users", le="0.1"}
http_request_duration_seconds_bucket{method="GET", path="/api/v1/users", le="0.5"}
http_request_duration_seconds_bucket{method="GET", path="/api/v1/users", le="1.0"}
http_request_duration_seconds_sum{method="GET", path="/api/v1/users"}
http_request_duration_seconds_count{method="GET", path="/api/v1/users"}

# Active connections gauge
http_connections_active

# Application-specific metrics
app_cache_hits_total
app_cache_misses_total
app_queue_depth
```

## Pod Annotations

Add these annotations to your pod spec for automatic scraping:

```yaml
metadata:
  annotations:
    prometheus.io/scrape: "true"
    prometheus.io/port: "8080"
    prometheus.io/path: "/metrics"
```

## Integration Checklist

- [ ] Add Prometheus client library to dependencies
- [ ] Implement `/health` endpoint
- [ ] Implement `/metrics` endpoint  
- [ ] Add pod annotations (see `scrape-config.yaml`)
- [ ] Configure service-specific alerts (see `service-alerts.yaml`)
- [ ] Test with `curl http://localhost:8080/metrics`
- [ ] Verify in Prometheus targets UI after deployment

## Testing Locally

```bash
# Port-forward Prometheus
kubectl port-forward -n observability svc/prometheus 9090:9090

# Check targets
open http://localhost:9090/targets

# Query metrics
curl -s 'http://localhost:9090/api/v1/query?query=up{job="your-service"}'
```

## Logs

Logs are automatically collected by Promtail. Use structured JSON logging for best results:

```json
{"level":"info","msg":"request processed","duration":0.042,"status":200}
```

Query in Grafana Explore:
```
{namespace="your-namespace", container="your-service"} |= "error"
```
