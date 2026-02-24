#!/bin/bash
set -euo pipefail

DEV_HOME="/home/dev"

echo "==> Installing MOTD..."
if [ -f /tmp/motd ]; then
  cp /tmp/motd /etc/motd
fi

echo "==> Creating projects workspace..."
mkdir -p "$DEV_HOME/projects"
chown dev:dev "$DEV_HOME/projects"

echo "==> Installing first-login setup script..."
cat > "$DEV_HOME/.claude-first-login.sh" << 'FIRSTLOGIN'
#!/bin/bash
# First-login setup — runs once, then disables itself

SETUP_FLAG="$HOME/.claude/.setup-done"

if [ -f "$SETUP_FLAG" ]; then
  return 0 2>/dev/null || exit 0
fi

echo ""
echo "========================================="
echo "  Welcome to One-Click Claude Droplet!"
echo "========================================="
echo ""
echo "Let's get you set up. This only runs once."
echo ""

# --- Anthropic API Key ---
if [ ! -f "$HOME/.claude/.credentials" ]; then
  echo "Claude Code needs your Anthropic API key."
  echo "Get one at: https://console.anthropic.com/"
  echo ""
  read -rp "Enter your Anthropic API key: " api_key

  if [ -n "$api_key" ]; then
    mkdir -p "$HOME/.claude"
    echo "$api_key" > "$HOME/.claude/.credentials"
    chmod 600 "$HOME/.claude/.credentials"

    # Export for current and future sessions
    export ANTHROPIC_API_KEY="$api_key"

    # Add to .bashrc if not already there
    if ! grep -q 'ANTHROPIC_API_KEY' "$HOME/.bashrc"; then
      cat >> "$HOME/.bashrc" << 'APIRC'

# Anthropic API key for Claude Code
if [ -f "$HOME/.claude/.credentials" ]; then
  export ANTHROPIC_API_KEY="$(cat "$HOME/.claude/.credentials")"
fi
APIRC
    fi

    echo "API key saved."
  else
    echo "Skipped. Set it later: echo 'your-key' > ~/.claude/.credentials"
  fi
  echo ""
fi

# --- Git Identity ---
if [ -z "$(git config --global user.name 2>/dev/null)" ]; then
  read -rp "Enter your git name (e.g., Jane Doe): " git_name
  if [ -n "$git_name" ]; then
    git config --global user.name "$git_name"
    echo "Git name set."
  fi
fi

if [ -z "$(git config --global user.email 2>/dev/null)" ]; then
  read -rp "Enter your git email: " git_email
  if [ -n "$git_email" ]; then
    git config --global user.email "$git_email"
    echo "Git email set."
  fi
fi

# --- Mark setup as done ---
mkdir -p "$HOME/.claude"
touch "$SETUP_FLAG"

echo ""
echo "Setup complete! You're ready to go."
echo "Try: cd ~/projects && git clone <repo> && cd <repo> && claude"
echo ""
FIRSTLOGIN

chmod +x "$DEV_HOME/.claude-first-login.sh"
chown dev:dev "$DEV_HOME/.claude-first-login.sh"

echo "==> Adding shell aliases for dev user..."
cat >> "$DEV_HOME/.bashrc" << 'ALIASES'

# One-Click Claude aliases
alias c='claude'
alias update-claude='npm update -g @anthropic-ai/claude-code && echo "Claude Code updated to $(claude --version 2>/dev/null || echo "latest")"'
alias projects='cd ~/projects'
ALIASES
chown dev:dev "$DEV_HOME/.bashrc"

echo "==> Configuring .bash_profile for dev user..."
cat > "$DEV_HOME/.bash_profile" << 'BASHPROFILE'
# Ensure bun and global npm binaries are in PATH
export PATH="$HOME/.bun/bin:/usr/local/bin:/usr/bin:$PATH"

# Source .bashrc for non-login shell settings
if [ -f "$HOME/.bashrc" ]; then
  . "$HOME/.bashrc"
fi

# Only run interactive setup if we have a real terminal
if [ -t 0 ]; then
  # First-login setup (runs once)
  if [ -f "$HOME/.claude-first-login.sh" ] && [ ! -f "$HOME/.claude/.setup-done" ]; then
    source "$HOME/.claude-first-login.sh"
  fi

  # tmux auto-attach (only for interactive SSH sessions, not scp/sftp)
  if [ -n "$SSH_CONNECTION" ] && [ -z "$TMUX" ] && command -v tmux &>/dev/null; then
    tmux attach-session -t main 2>/dev/null || tmux new-session -s main
  fi
fi
BASHPROFILE

chown dev:dev "$DEV_HOME/.bash_profile"

echo "==> First-boot setup complete."
