#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KCTL=(docker exec k0s-sandbox-node k0s kubectl)

if ! ls "$ROOT_DIR"/k8s/*.yaml >/dev/null 2>&1; then
  echo "No YAML manifests found under $ROOT_DIR/k8s"
  exit 1
fi

echo "Applying app manifests..."
{
  first=1
  for f in "$ROOT_DIR"/k8s/*.yaml; do
    if [ "$first" -eq 0 ]; then
      echo "---"
    fi
    cat "$f"
    first=0
  done
} | docker exec -i k0s-sandbox-node k0s kubectl apply -f -

echo "Waiting for deployments to become ready..."
"${KCTL[@]}" -n vote rollout status deployment/redis
"${KCTL[@]}" -n vote rollout status deployment/db
"${KCTL[@]}" -n vote rollout status deployment/vote
"${KCTL[@]}" -n vote rollout status deployment/worker
"${KCTL[@]}" -n vote rollout status deployment/result

echo
echo "Application endpoints:"
echo "- Vote UI:   http://localhost:30080"
echo "- Result UI: http://localhost:30081"
