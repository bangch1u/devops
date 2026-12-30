#!/usr/bin/env bash
set -euo pipefail

echo "=========================================="
echo " [4/5] Setting up Nginx Reverse Proxy"
echo "=========================================="

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
COMPOSE_FILE="$ROOT_DIR/docker/nginx/compose.yaml"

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

mkdir -p "$ROOT_DIR/configs/nginx/conf.d" "$ROOT_DIR/configs/nginx/certs"

# Kiểm tra cú pháp cấu hình trước khi khởi chạy
$DOCKER_CMD run --rm \
  -v "$ROOT_DIR/configs/nginx/nginx.conf:/etc/nginx/nginx.conf:ro" \
  -v "$ROOT_DIR/configs/nginx/conf.d:/etc/nginx/conf.d:ro" \
  nginx:stable-alpine nginx -t

$DOCKER_CMD compose -f "$COMPOSE_FILE" up -d

echo "✅ Nginx Reverse Proxy is up and running!"
