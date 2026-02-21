#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COMPOSE_FILE="$ROOT_DIR/docker-compose.yml"
KUBECONFIG_FILE="$ROOT_DIR/.kubeconfig"
CLUSTER_CONTAINER="k0s-sandbox-node"

if ! command -v docker >/dev/null 2>&1; then
  echo "docker is required"
  exit 1
fi

echo "[1/6] Starting k0s cluster container..."
docker compose -f "$COMPOSE_FILE" up -d

echo "[2/6] Enforcing container DNS resolvers..."
docker exec "$CLUSTER_CONTAINER" sh -ec "echo 'nameserver 1.1.1.1' > /etc/resolv.conf; echo 'nameserver 8.8.8.8' >> /etc/resolv.conf; echo 'options ndots:0' >> /etc/resolv.conf"

echo "[3/6] Waiting for Kubernetes API to become reachable..."
for i in $(seq 1 120); do
  if docker exec "$CLUSTER_CONTAINER" k0s kubectl get --raw='/readyz' >/dev/null 2>&1; then
    break
  fi
  sleep 2
  if [ "$i" -eq 120 ]; then
    echo "Kubernetes API did not become ready in time"
    exit 1
  fi
done

echo "[4/6] Exporting kubeconfig to $KUBECONFIG_FILE"
docker exec "$CLUSTER_CONTAINER" k0s kubeconfig admin > "$KUBECONFIG_FILE"
sed -i 's#server: https://.*:6443#server: https://127.0.0.1:6443#' "$KUBECONFIG_FILE"

echo "[5/6] Waiting for node registration..."
for i in $(seq 1 120); do
  if docker exec "$CLUSTER_CONTAINER" k0s kubectl get nodes --no-headers 2>/dev/null | grep -q .; then
    break
  fi
  sleep 2
  if [ "$i" -eq 120 ]; then
    echo "No nodes registered. Check: docker logs $CLUSTER_CONTAINER"
    exit 1
  fi
done

echo "[6/6] Waiting for node Ready condition..."
for i in $(seq 1 180); do
  if docker exec "$CLUSTER_CONTAINER" k0s kubectl get nodes --no-headers 2>/dev/null | grep -q ' Ready '; then
    docker exec "$CLUSTER_CONTAINER" k0s kubectl get nodes
    echo "Cluster is ready. Use: export KUBECONFIG=$KUBECONFIG_FILE"
    exit 0
  fi
  sleep 2
  if [ "$i" -eq 180 ]; then
    echo "Node is not Ready. Check: docker logs $CLUSTER_CONTAINER"
    docker exec "$CLUSTER_CONTAINER" k0s kubectl get nodes -o wide || true
    exit 1
  fi
done
