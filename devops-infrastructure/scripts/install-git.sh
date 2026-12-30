#!/usr/bin/env bash
set -euo pipefail

echo "=========================================="
echo " [1/5] Installing Git & Essential Tools"
echo "=========================================="

if [ "$(id -u)" -ne 0 ]; then
  SUDO="sudo"
else
  SUDO=""
fi

if command -v apt-get >/dev/null 2>&1; then
  $SUDO apt-get update -y
  $SUDO apt-get install -y git curl ca-certificates gnupg lsb-release
elif command -v dnf >/dev/null 2>&1; then
  $SUDO dnf install -y git curl ca-certificates gnupg2
elif command -v yum >/dev/null 2>&1; then
  $SUDO yum install -y git curl ca-certificates gnupg2
else
  echo "Error: Unsupported package manager. Please install Git manually." >&2
  exit 1
fi

git --version

# Cấu hình mặc định cho Git (tùy chọn qua biến môi trường)
$SUDO git config --system init.defaultBranch main || true

if [ -n "${GIT_USER_NAME:-}" ]; then
  git config --global user.name "$GIT_USER_NAME"
fi

if [ -n "${GIT_USER_EMAIL:-}" ]; then
  git config --global user.email "$GIT_USER_EMAIL"
fi

echo "✅ Git installation completed!"
