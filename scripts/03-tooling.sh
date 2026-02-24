#!/bin/bash
set -euo pipefail

echo "==> Installing Node.js LTS (v22.x)..."
curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
apt-get install -y nodejs

echo "==> Verifying Node.js installation..."
node --version
npm --version

echo "==> Installing Bun..."
su - dev -c 'curl -fsSL https://bun.sh/install | bash'

echo "==> Installing Claude Code CLI..."
npm install -g @anthropic-ai/claude-code

echo "==> Verifying Claude CLI installation..."
claude --version || echo "Claude CLI installed (version check may require API key)"

echo "==> Setting up PATH for dev user..."
cat >> /home/dev/.bashrc << 'PATHSETUP'

# Ensure global npm binaries are in PATH
export PATH="/usr/bin:/usr/local/bin:$HOME/.bun/bin:$PATH"
PATHSETUP
chown dev:dev /home/dev/.bashrc

echo "==> Development tooling complete."
