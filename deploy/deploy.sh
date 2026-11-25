#!/usr/bin/env bash
# Usage on the host: sudo /opt/niramaya/deploy.sh [api] [web]
# Pulls the latest images from ECR and (re)starts the stack.
set -euo pipefail
cd /opt/niramaya
source ./env.sh

aws ecr get-login-password --region "$AWS_REGION" |
  docker login --username AWS --password-stdin "$REGISTRY"

profiles=()
for svc in "$@"; do profiles+=(--profile "$svc"); done

docker compose "${profiles[@]}" pull --ignore-pull-failures
docker compose "${profiles[@]}" up -d --remove-orphans
docker image prune -f
