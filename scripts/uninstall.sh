#!/bin/bash
# uninstall.sh - Remove observability stack from Kubernetes
# Usage: ./scripts/uninstall.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

echo "=== Observability Platform Uninstallation ==="
echo ""
echo "WARNING: This will delete all observability components and their data."
echo ""

# Confirm
read -p "Are you sure you want to continue? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 0
fi

echo ""
echo "Removing components..."

# Remove Grafana
echo "[1/5] Removing Grafana..."
kubectl delete -f "$REPO_ROOT/deploy/k8s/grafana/" --ignore-not-found=true 2>/dev/null || true

# Remove Promtail
echo "[2/5] Removing Promtail..."
kubectl delete -f "$REPO_ROOT/deploy/k8s/agents/" --ignore-not-found=true 2>/dev/null || true

# Remove Loki
echo "[3/5] Removing Loki..."
kubectl delete -f "$REPO_ROOT/deploy/k8s/loki/" --ignore-not-found=true 2>/dev/null || true

# Remove Prometheus and Alertmanager
echo "[4/5] Removing Prometheus and Alertmanager..."
kubectl delete -f "$REPO_ROOT/deploy/k8s/prometheus/" --ignore-not-found=true 2>/dev/null || true

# Remove ConfigMaps
echo "Removing ConfigMaps..."
kubectl delete configmap grafana-dashboards -n observability --ignore-not-found=true 2>/dev/null || true

# Optionally remove namespace (this will delete all remaining resources and PVCs)
echo ""
read -p "Delete namespace 'observability' and all PVCs? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "[5/5] Removing namespace..."
    kubectl delete -f "$REPO_ROOT/deploy/k8s/namespaces/" --ignore-not-found=true 2>/dev/null || true
    echo "Namespace deleted. All PVCs have been removed."
else
    echo "[5/5] Keeping namespace 'observability' and PVCs."
    echo "To manually delete: kubectl delete namespace observability"
fi

echo ""
echo "=== Uninstallation Complete ==="
