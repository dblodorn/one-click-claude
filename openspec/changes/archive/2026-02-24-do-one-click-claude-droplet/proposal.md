## Why

Working on web and iOS app repositories with Claude Code currently requires a fully configured development machine. There's no quick way to spin up a secure, ready-to-go remote environment that can be accessed from an iOS terminal app (a-Shell, Blink Shell) over SSH. A DigitalOcean one-click deploy droplet pre-bundled with Claude CLI, git, and essential tooling would let developers start coding with Claude from their phone in minutes.

## What Changes

- Create a Packer template that builds a DigitalOcean droplet image with Claude Code CLI, Node.js, git, and essential development dependencies pre-installed
- Include a cloud-init / first-boot script that handles SSH key setup, security hardening (firewall, fail2ban, unattended upgrades, root login disabled), and initial configuration
- Provide a setup script that prompts for Claude API key on first SSH login and persists it securely
- Bundle minimal but sufficient tooling for web/iOS app development (Node.js, npm/bun, Python, common CLIs)
- Document the one-click deploy workflow from phone to working Claude session

## Capabilities

### New Capabilities
- `droplet-image`: Packer template and provisioning scripts to build the DigitalOcean marketplace-ready image with all dependencies
- `security-hardening`: SSH lockdown, UFW firewall, fail2ban, unattended security updates, and non-root user setup
- `first-boot-setup`: Cloud-init and first-login scripts that configure Claude API key, git identity, and project workspace
- `ios-terminal-access`: SSH configuration and MOTD/shell UX optimized for iOS terminal apps (a-Shell, Blink Shell)

### Modified Capabilities

## Impact

- New Packer build pipeline and provisioning scripts
- Dependency on DigitalOcean API / marketplace submission process
- Requires users to have a DigitalOcean account and Claude API key
- SSH-based access pattern — no web UI involved
