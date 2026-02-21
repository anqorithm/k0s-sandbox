#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COMPOSE_FILE="$ROOT_DIR/docker-compose.yml"

if [ -f "$ROOT_DIR/.kubeconfig" ]; then
  rm -f "$ROOT_DIR/.kubeconfig"
fi

docker compose -f "$COMPOSE_FILE" down -v

echo "k0s full app sandbox stopped and volumes removed."
