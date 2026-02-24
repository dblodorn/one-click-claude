# One-Click Claude Droplet

A DigitalOcean droplet image pre-configured with Claude Code CLI, security hardening, and development tooling. Deploy and start coding with Claude from your phone via SSH.

## Prerequisites

- [Packer](https://developer.hashicorp.com/packer/install) (1.9+)
- [DigitalOcean account](https://cloud.digitalocean.com/) with an API token
- An [Anthropic API key](https://console.anthropic.com/) for Claude

## Build the Image

```bash
export DIGITALOCEAN_TOKEN="your-do-api-token"
cd packer
packer init .
packer build droplet.pkr.hcl
```

This creates a DigitalOcean snapshot (Ubuntu 24.04 LTS, NYC3, 8GB/2vCPU/100GB).

## Deploy

1. Go to DigitalOcean > Images > Snapshots
2. Find the `one-click-claude` snapshot
3. Click **Create Droplet** (select 8GB/2vCPU/100GB, NYC3)
4. Add your SSH key
5. Create

## Connect

```bash
ssh dev@<droplet-ip>
```

On first login you'll be prompted for:
- Anthropic API key
- Git name and email

Then you're ready:

```bash
cd ~/projects
git clone <your-repo>
cd <your-repo>
claude
```

## What's Included

- **Claude Code CLI** (latest, updatable via `update-claude`)
- **Node.js** LTS (v22.x) + npm
- **Bun** (fast JS runtime/package manager)
- **Git**, build-essential, Python 3, curl, wget
- **tmux** (auto-attaches on SSH login for session persistence)
- **Security**: SSH key-only auth, UFW firewall, fail2ban, unattended upgrades

## Shell Aliases

| Alias | Command |
|-------|---------|
| `c` | `claude` |
| `update-claude` | `npm update -g @anthropic-ai/claude-code` |
| `projects` | `cd ~/projects` |

## iOS Terminal Apps

Works with [Blink Shell](https://blink.sh/) and [a-Shell](https://holzschu.github.io/a-Shell_iOS/). SSH keepalive is configured for mobile connections. tmux auto-attach preserves your session across disconnects.
