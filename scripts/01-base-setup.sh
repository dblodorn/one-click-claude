#!/bin/bash
set -euo pipefail

echo "==> Waiting for cloud-init and apt locks to release..."
cloud-init status --wait 2>/dev/null || true
while fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1; do
  echo "Waiting for dpkg lock..."
  sleep 5
done
while fuser /var/lib/apt/lists/lock >/dev/null 2>&1; do
  echo "Waiting for apt lists lock..."
  sleep 5
done

echo "==> Updating system packages..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get upgrade -y

echo "==> Installing base packages..."
apt-get install -y \
  build-essential \
  curl \
  wget \
  python3 \
  python3-pip \
  git \
  tmux \
  jq \
  unzip \
  ca-certificates \
  gnupg

echo "==> Configuring 2GB swap file..."
fallocate -l 2G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab

echo "==> Base setup complete."
