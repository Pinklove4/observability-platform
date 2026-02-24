# Runbooks

## HighErrorRate

**Severity**: critical  
**Summary**: Service error rate exceeds acceptable threshold.

### Diagnostics

```bash
# Check current error rate
kubectl exec -n observability deployment/prometheus -- \
  promtool query instant 'sum(rate(http_requests_total{status=~"5.."}[5m])) / sum(rate(http_requests_total[5m]))'

# Get recent error logs
kubectl logs -n <namespace> deployment/<service> --since=10m | grep -i error

# Check Loki for error patterns
# In Grafana Explore: {namespace="<namespace>", container="<service>"} |= "error"
```

### Common Causes

1. **Downstream dependency failure**: Check dependent services
2. **Resource exhaustion**: Check pod memory/CPU limits
3. **Bad deployment**: Recent rollout? Check `kubectl rollout status`
4. **Database issues**: Check connection pool, query latency

### Resolution

```bash
# Rollback if recent deployment
kubectl rollout undo deployment/<service> -n <namespace>

# Scale up if load-related
kubectl scale deployment/<service> --replicas=<N> -n <namespace>

# Restart pods if stuck state
kubectl rollout restart deployment/<service> -n <namespace>
```

---

## HighLatencyP95

**Severity**: warning  
**Summary**: P95 response latency above SLO threshold.

### Diagnostics

```bash
# Check current P95
kubectl exec -n observability deployment/prometheus -- \
  promtool query instant 'histogram_quantile(0.95, sum(rate(http_request_duration_seconds_bucket[5m])) by (le))'

# Check for resource throttling
kubectl top pods -n <namespace>

# Check HPA status
kubectl get hpa -n <namespace>
```

### Common Causes

1. **Insufficient replicas**: HPA not scaling fast enough
2. **Slow database queries**: Check query logs
3. **Network latency**: Cross-AZ traffic, DNS issues
4. **GC pressure**: Memory limits too low

### Resolution

```bash
# Increase replicas
kubectl scale deployment/<service> --replicas=<N> -n <namespace>

# Adjust HPA thresholds
kubectl edit hpa <service> -n <namespace>

# Check for slow queries in logs
kubectl logs deployment/<service> -n <namespace> | grep -i "slow\|duration"
```

---

## PodCrashLooping

**Severity**: critical  
**Summary**: Pod restarting repeatedly (>3 restarts in 10m).

### Diagnostics

```bash
# Check restart count and reason
kubectl get pods -n <namespace> -o wide
kubectl describe pod <pod-name> -n <namespace>

# Get previous container logs
kubectl logs <pod-name> -n <namespace> --previous

# Check events
kubectl get events -n <namespace> --sort-by='.lastTimestamp' | tail -20
```

### Common Causes

1. **OOMKilled**: Container exceeding memory limits
2. **Liveness probe failure**: Health check failing
3. **Missing config/secret**: ConfigMap or Secret not found
4. **Image pull error**: Invalid image or registry auth

### Resolution

```bash
# For OOMKilled - increase memory limit
kubectl set resources deployment/<deployment> -n <namespace> --limits=memory=512Mi

# For probe failures - check endpoint
kubectl exec <pod-name> -n <namespace> -- curl -s localhost:<port>/health

# For config issues
kubectl get configmap,secret -n <namespace>
```

---

## TargetDown

**Severity**: warning  
**Summary**: Prometheus cannot scrape one or more targets.

### Diagnostics

```bash
# List down targets
kubectl exec -n observability deployment/prometheus -- \
  wget -qO- localhost:9090/api/v1/targets | jq '.data.activeTargets[] | select(.health=="down")'

# Check if pods are running
kubectl get pods -n <namespace> -l <selector>

# Test connectivity from prometheus pod
kubectl exec -n observability deployment/prometheus -- wget -qO- http://<service>.<namespace>:9090/metrics
```

### Common Causes

1. **Service misconfiguration**: Wrong port or path
2. **NetworkPolicy blocking**: Check network policies
3. **Pod not running**: Deployment scaled to 0 or crashed
4. **Annotation missing**: `prometheus.io/scrape: "true"` not set

### Resolution

```bash
# Verify annotations
kubectl get pods -n <namespace> -o jsonpath='{.items[*].metadata.annotations}'

# Check service endpoints
kubectl get endpoints <service> -n <namespace>

# Verify port matches scrape config
kubectl get svc <service> -n <namespace> -o yaml
```

---

## PrometheusConfigReloadFailed

**Severity**: warning  
**Summary**: Prometheus failed to reload configuration.

### Diagnostics

```bash
# Check Prometheus logs
kubectl logs -n observability deployment/prometheus | grep -i "error\|failed"

# Validate config syntax
kubectl exec -n observability deployment/prometheus -- promtool check config /etc/prometheus/prometheus.yml

# Check ConfigMap content
kubectl get configmap prometheus-config -n observability -o yaml
```

### Common Causes

1. **YAML syntax error**: Invalid prometheus.yml
2. **Invalid rule file**: Bad PromQL in alert rules
3. **Missing referenced file**: Recording rule file not mounted

### Resolution

```bash
# Validate config locally
promtool check config prometheus.yml

# Check alert rules
promtool check rules alerts/*.yaml

# Force config reload (if running with --web.enable-lifecycle)
kubectl exec -n observability deployment/prometheus -- \
  wget -qO- --post-data='' localhost:9090/-/reload
```
