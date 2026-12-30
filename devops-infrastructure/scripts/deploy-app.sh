#!/usr/bin/env bash
set -euo pipefail

ENV_NAME="${1:-production}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
ENV_DIR="$ROOT_DIR/environments/$ENV_NAME"

echo "=========================================="
echo " [5/5] Deploying Application ($ENV_NAME)"
echo "=========================================="

if [ ! -d "$ENV_DIR" ]; then
  echo "Error: Environment '$ENV_NAME' not found at $ENV_DIR" >&2
  echo "Usage: $0 [dev|production]" >&2
  exit 1
fi

ENV_FILE="$ENV_DIR/.env"
if [ ! -f "$ENV_FILE" ]; then
  if [ -f "$ENV_DIR/.env.example" ]; then
    echo "⚠️ Warning: $ENV_FILE not found. Copying from .env.example..."
    cp "$ENV_DIR/.env.example" "$ENV_FILE"
  else
    echo "Error: Missing $ENV_FILE" >&2
    exit 1
  fi
fi

COMPOSE_FILE="$ENV_DIR/compose.yaml"
if [ ! -f "$COMPOSE_FILE" ]; then
  echo "Error: Missing $COMPOSE_FILE" >&2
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

echo "📥 Pulling latest images..."
$DOCKER_CMD compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" pull

echo "🚀 Starting services..."
$DOCKER_CMD compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" up -d --remove-orphans

echo "🧹 Cleaning up dangling images..."
$DOCKER_CMD image prune -f

echo "✅ Application deployed successfully for environment: $ENV_NAME"
$DOCKER_CMD compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" ps
