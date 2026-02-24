#!/bin/bash
# port-forward.sh - Port forward Grafana and Prometheus for local access
# Usage: ./scripts/port-forward.sh

set -euo pipefail

GRAFANA_PORT=${GRAFANA_PORT:-3000}
PROMETHEUS_PORT=${PROMETHEUS_PORT:-9090}
ALERTMANAGER_PORT=${ALERTMANAGER_PORT:-9093}

echo "=== Observability Platform Port Forwarding ==="
echo ""

# Check kubectl
if ! command -v kubectl &> /dev/null; then
    echo "ERROR: kubectl not found."
    exit 1
fi

# Check if services exist
if ! kubectl get svc grafana -n observability &> /dev/null; then
    echo "ERROR: Grafana service not found. Run install.sh first."
    exit 1
fi

echo "Starting port-forwards..."
echo ""
echo "  Grafana:      http://localhost:$GRAFANA_PORT"
echo "  Prometheus:   http://localhost:$PROMETHEUS_PORT"
echo "  Alertmanager: http://localhost:$ALERTMANAGER_PORT"
echo ""
echo "Press Ctrl+C to stop."
echo ""

# Cleanup function
cleanup() {
    echo ""
    echo "Stopping port-forwards..."
    kill $(jobs -p) 2>/dev/null || true
    exit 0
}

trap cleanup SIGINT SIGTERM

# Start port-forwards in background
kubectl port-forward svc/grafana -n observability $GRAFANA_PORT:3000 &
kubectl port-forward svc/prometheus -n observability $PROMETHEUS_PORT:9090 &
kubectl port-forward svc/alertmanager -n observability $ALERTMANAGER_PORT:9093 &

# Wait for all background processes
wait
