# k0s Full App Sandbox

This repository is a practical experiment to evaluate **k0s** by deploying a full multi-service application on a local Kubernetes cluster that runs inside Docker.

## Experiment Goal

Build a repeatable local lab that helps answer:

- How fast can we bootstrap a Kubernetes environment with k0s?
- How simple is day-1 and day-2 operations for a small team?
- Is k0s suitable for lightweight production, edge, CI, or training environments?

## What Is Included

- A **Dockerized k0s cluster** (single node, controller + worker enabled)
- A **full sample application** (Example Voting App architecture):
  - vote web frontend
  - worker service
  - result web frontend
  - redis
  - postgres
- Scripts for setup, deployment, and teardown
- A short presentation file for stakeholder review

## Architecture

Host machine (Docker + kubectl)

- `k0s-sandbox-node` container runs Kubernetes control-plane + worker
- Kubernetes namespace `vote` runs all app components
- NodePort services exposed on host:
  - `http://localhost:30080` (vote UI)
  - `http://localhost:30081` (result UI)

## Prerequisites

Install locally:

- Docker Engine (with Compose v2)
- `kubectl`

Check:

```bash
docker --version
docker compose version
kubectl version --client
```

## Quick Start

```bash
make bootstrap
make deploy
```

Then open:

- `http://localhost:30080`
- `http://localhost:30081`

## Verify the Experiment

```bash
export KUBECONFIG=$(pwd)/.kubeconfig
kubectl get nodes
kubectl -n vote get pods
kubectl -n vote get svc
```

Expected:

- Node status is `Ready`
- Pods are `Running`
- Services `vote` and `result` expose NodePorts `30080` and `30081`

## Cleanup

```bash
make destroy
```

## Demo

![make deploy output](assets/make-deploy-output.png)
Caption: Figure 1. Running `make deploy` - applying manifests and waiting for all deployments to roll out.

![k9s pods overview](assets/k9s-pods-overview.png)
Caption: Figure 2. k9s terminal UI showing all pods across kube-system and vote namespaces.

![App logs output](assets/app-logs-output.png)
Caption: Figure 3. Live logs from the vote and result services via `make logs`.

![make destroy output](assets/make-destroy-output.png)
Caption: Figure 4. Running `make destroy` - container, volume, and network removed cleanly.

![make bootstrap output](assets/make-bootstrap-output.png)
Caption: Figure 5. Running `make bootstrap` - cluster startup through to node Ready state in ~42 seconds.

![kubectl get nodes](assets/kubectl-get-nodes.png)
Caption: Figure 6. `kubectl get nodes` confirming the k0s control-plane node is Ready.

![kubectl system pods](assets/kubectl-system-pods.png)
Caption: Figure 7. `kubectl get pods -A` showing all kube-system components running after bootstrap.

![make deploy rollout](assets/make-deploy-rollout.png)
Caption: Figure 8. Second `make deploy` run - manifests applied and all deployments successfully rolled out.

![Vote UI in browser](assets/vote-ui-browser.png)
Caption: Figure 9. Vote web UI at localhost:30080 - Cats vs Dogs voting page.

![Result UI in browser](assets/result-ui-browser.png)
Caption: Figure 10. Result web UI at localhost:30081 - live voting results dashboard.
