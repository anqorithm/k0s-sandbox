SHELL := /bin/bash

.PHONY: help bootstrap deploy status logs destroy restart

help:
	@echo "k0s Full App Sandbox commands:"
	@echo "  make bootstrap  - Start k0s cluster and export kubeconfig"
	@echo "  make deploy     - Deploy all app manifests"
	@echo "  make status     - Show nodes, pods, and services"
	@echo "  make logs       - Show recent logs from app deployments"
	@echo "  make destroy    - Stop and remove cluster"
	@echo "  make restart    - destroy + bootstrap + deploy"

bootstrap:
	./scripts/bootstrap.sh

deploy:
	./scripts/deploy-app.sh

status:
	docker exec k0s-sandbox-node k0s kubectl get nodes
	docker exec k0s-sandbox-node k0s kubectl -n vote get pods
	docker exec k0s-sandbox-node k0s kubectl -n vote get svc

logs:
	docker exec k0s-sandbox-node k0s kubectl -n vote logs deploy/vote --tail=30 || true
	docker exec k0s-sandbox-node k0s kubectl -n vote logs deploy/worker --tail=30 || true
	docker exec k0s-sandbox-node k0s kubectl -n vote logs deploy/result --tail=30 || true

destroy:
	./scripts/destroy.sh

restart: destroy bootstrap deploy
