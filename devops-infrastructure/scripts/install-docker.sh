#!/usr/bin/env bash
set -euo pipefail

echo "=========================================="
echo " [2/5] Installing Docker & Docker Compose"
echo "=========================================="

if [ "$(id -u)" -ne 0 ]; then
  SUDO="sudo"
else
  SUDO=""
fi

if command -v docker >/dev/null 2>&1; then
  echo "ℹ️ Docker is already installed: $(docker --version)"
else
  curl -fsSL https://get.docker.com | $SUDO sh
fi

# Kích hoạt Docker khởi động cùng hệ thống
if command -v systemctl >/dev/null 2>&1; then
  $SUDO systemctl enable docker
  $SUDO systemctl start docker
fi

# Thêm user hiện tại vào group docker để chạy không cần sudo
TARGET_USER="${SUDO_USER:-$(whoami)}"
if [ "$TARGET_USER" != "root" ]; then
  $SUDO usermod -aG docker "$TARGET_USER" || true
  echo "ℹ️ Added user '$TARGET_USER' to 'docker' group (re-login to apply without sudo)."
fi

# Tạo Docker network dùng chung cho Nginx, Portainer và ứng dụng
NETWORK_NAME="${DOCKER_NETWORK:-devops-net}"
if ! $SUDO docker network inspect "$NETWORK_NAME" >/dev/null 2>&1; then
  $SUDO docker network create "$NETWORK_NAME"
  echo "✅ Created shared Docker network: $NETWORK_NAME"
else
  echo "ℹ️ Shared Docker network '$NETWORK_NAME' already exists."
fi

$SUDO docker --version
$SUDO docker compose version

echo "✅ Docker setup completed!"
