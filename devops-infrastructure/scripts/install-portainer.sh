#!/usr/bin/env bash
set -euo pipefail

echo "=========================================="
echo " [3/5] Deploying Portainer CE"
echo "=========================================="

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
COMPOSE_FILE="$ROOT_DIR/docker/portainer/compose.yaml"

if ! command -v docker >/dev/null 2>&1; then
  echo "Error: Docker is not installed. Run ./scripts/install-docker.sh first." >&2
  exit 1
fi

DOCKER_CMD="docker"
if ! docker info >/dev/null 2>&1; then
  DOCKER_CMD="sudo docker"
fi

NETWORK_NAME="${DOCKER_NETWORK:-devops-net}"
if ! $DOCKER_CMD network inspect "$NETWORK_NAME" >/dev/null 2>&1; then
  $DOCKER_CMD network create "$NETWORK_NAME"
fi

$DOCKER_CMD compose -f "$COMPOSE_FILE" up -d

SERVER_IP="$(hostname -I 2>/dev/null | awk '{print $1}' || echo 'localhost')"
echo "✅ Portainer is running!"
echo "👉 Access UI (HTTPS): https://${SERVER_IP}:${PORTAINER_HTTPS_PORT:-9443}"
