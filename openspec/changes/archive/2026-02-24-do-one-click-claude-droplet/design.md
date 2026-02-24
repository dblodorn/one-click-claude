## Context

Developers increasingly want to use Claude Code for web and iOS app development from mobile devices. iOS terminal apps like Blink Shell and a-Shell support SSH connections, making remote development viable. However, setting up a properly configured remote server with Claude CLI, security hardening, and development tooling is tedious and error-prone. A pre-built DigitalOcean droplet image eliminates this setup burden.

Target droplet specification: **8 GB Memory / 2 AMD vCPUs / 100 GB Disk / NYC3 / Ubuntu 24.04 (LTS) x64**

## Goals / Non-Goals

**Goals:**
- One-click deploy a droplet that's ready for Claude Code development within 5 minutes of first SSH login
- Secure by default: SSH key-only auth, firewall, fail2ban, automatic security updates
- Minimal but sufficient tooling for web/iOS app repositories (Node.js, git, Python, common build tools)
- Optimized SSH and shell experience for iOS terminal apps
- Simple API key configuration on first login

**Non-Goals:**
- DigitalOcean Marketplace submission (future iteration — start with custom image)
- Web-based IDE or VS Code remote (SSH-only)
- Multi-user / team access on a single droplet
- GPU support or ML workloads
- Docker or container orchestration pre-installed
- Custom domain or HTTPS setup

## Decisions

### 1. Packer for image building (over manual snapshots or Terraform)

Packer produces reproducible, version-controlled images. Manual snapshots drift over time. Terraform is for infrastructure provisioning, not image building. Packer with the DigitalOcean builder is the standard approach for custom droplet images.

**Alternative considered**: Shell script that runs on a fresh droplet — harder to reproduce, slower for end users.

### 2. Ubuntu 24.04 LTS as base (over Debian or Alpine)

Ubuntu 24.04 is the user's chosen OS. LTS provides 5 years of support. Widest package availability and best DigitalOcean integration. Claude Code and Node.js have first-class Ubuntu support.

### 3. Cloud-init for first-boot configuration (over custom systemd services)

Cloud-init is the standard for DigitalOcean droplet initialization. It handles SSH key injection, user creation, and one-time setup natively. No custom service management needed.

### 4. Claude Code installed via npm globally (over building from source)

`npm install -g @anthropic-ai/claude-code` is the official installation method. Simple, updatable via `npm update -g`. Node.js (LTS) is a prerequisite.

### 5. API key via first-login interactive prompt (over cloud-init user-data or env file)

Cloud-init user-data is visible in droplet metadata (security risk for API keys). A first-login prompt using a shell script triggered by `.bash_profile` is secure and user-friendly. The key is stored in `~/.claude/.credentials` with `600` permissions.

### 6. Non-root user `dev` for development (over using root)

Running Claude Code as root is a security risk. A dedicated `dev` user with sudo access follows security best practices. SSH login defaults to this user.

### 7. Bun as package manager alongside npm (over npm-only)

Bun is significantly faster for package installation and script execution, which matters on a constrained 2-vCPU machine. Include both for compatibility.

## Risks / Trade-offs

- **[Claude CLI version pinning]** → Install latest at build time; include `update-claude` alias for easy updates. Image may ship with slightly older version.
- **[API key security]** → Key stored in user home with restrictive permissions. Not in environment variables or cloud-init metadata. Risk: someone with root access to the droplet can read it.
- **[8GB RAM may be tight for large projects]** → Claude Code itself uses moderate memory, but `npm install` on large projects can spike. Swap file (2GB) configured as safety net.
- **[Image size on disk]** → Pre-installing tooling increases image size. 100GB disk provides ample headroom. Keep installations minimal.
- **[DigitalOcean API token needed for Packer]** → Required only at build time, not on the deployed droplet. Document this clearly.

## Open Questions

- Should we include tmux or screen pre-installed for session persistence? (Leaning yes — essential for mobile SSH where connections drop)
- Should the MOTD include a quick-start guide with common Claude commands?
