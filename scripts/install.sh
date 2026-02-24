#!/bin/bash
# install.sh - Deploy observability stack to Kubernetes
# Usage: ./scripts/install.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

echo "=== Observability Platform Installation ==="
echo ""

# Check kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "ERROR: kubectl not found. Please install kubectl first."
    exit 1
fi

# Check cluster connectivity
if ! kubectl cluster-info &> /dev/null; then
    echo "ERROR: Cannot connect to Kubernetes cluster. Check your kubeconfig."
    exit 1
fi

echo "Connected to cluster: $(kubectl config current-context)"
echo ""

# Create namespace
echo "[1/7] Creating namespace..."
kubectl apply -f "$REPO_ROOT/deploy/k8s/namespaces/observability-namespace.yaml"

# Create dashboards ConfigMap from JSON files
echo "[2/7] Creating dashboard ConfigMaps..."
kubectl create configmap grafana-dashboards \
    --from-file="$REPO_ROOT/dashboards/" \
    --namespace=observability \
    --dry-run=client -o yaml | kubectl apply -f -

# Deploy Prometheus
echo "[3/7] Deploying Prometheus..."
kubectl apply -f "$REPO_ROOT/deploy/k8s/prometheus/rbac.yaml"
kubectl apply -f "$REPO_ROOT/deploy/k8s/prometheus/pvc.yaml"
kubectl apply -f "$REPO_ROOT/deploy/k8s/prometheus/configmap.yaml"
kubectl apply -f "$REPO_ROOT/deploy/k8s/prometheus/rules-configmap.yaml"
kubectl apply -f "$REPO_ROOT/deploy/k8s/prometheus/deployment.yaml"
kubectl apply -f "$REPO_ROOT/deploy/k8s/prometheus/service.yaml"
kubectl apply -f "$REPO_ROOT/deploy/k8s/prometheus/alertmanager.yaml"

# Deploy Loki
echo "[4/7] Deploying Loki..."
kubectl apply -f "$REPO_ROOT/deploy/k8s/loki/configmap.yaml"
kubectl apply -f "$REPO_ROOT/deploy/k8s/loki/statefulset.yaml"
kubectl apply -f "$REPO_ROOT/deploy/k8s/loki/service.yaml"

# Deploy Promtail
echo "[5/7] Deploying Promtail..."
kubectl apply -f "$REPO_ROOT/deploy/k8s/agents/promtail-rbac.yaml"
kubectl apply -f "$REPO_ROOT/deploy/k8s/agents/promtail-configmap.yaml"
kubectl apply -f "$REPO_ROOT/deploy/k8s/agents/promtail-daemonset.yaml"

# Deploy Grafana
echo "[6/7] Deploying Grafana..."
kubectl apply -f "$REPO_ROOT/deploy/k8s/grafana/secret.yaml"
kubectl apply -f "$REPO_ROOT/deploy/k8s/grafana/pvc.yaml"
kubectl apply -f "$REPO_ROOT/deploy/k8s/grafana/datasources-configmap.yaml"
kubectl apply -f "$REPO_ROOT/deploy/k8s/grafana/dashboards-config-configmap.yaml"
kubectl apply -f "$REPO_ROOT/deploy/k8s/grafana/deployment.yaml"
kubectl apply -f "$REPO_ROOT/deploy/k8s/grafana/service.yaml"

# Wait for deployments
echo "[7/7] Waiting for deployments to be ready..."
kubectl rollout status deployment/prometheus -n observability --timeout=120s || true
kubectl rollout status deployment/grafana -n observability --timeout=120s || true
kubectl rollout status deployment/alertmanager -n observability --timeout=120s || true
kubectl rollout status statefulset/loki -n observability --timeout=120s || true

echo ""
echo "=== Installation Complete ==="
echo ""
echo "Components deployed to 'observability' namespace:"
kubectl get pods -n observability
echo ""
echo "Next steps:"
echo "  1. Update <CHANGE_ME> placeholders in secrets and configs"
echo "  2. Run ./scripts/port-forward.sh to access UIs"
echo "  3. Access Grafana at http://localhost:3000"
echo "  4. Access Prometheus at http://localhost:9090"
echo ""
