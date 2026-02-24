## ADDED Requirements

### Requirement: Packer template builds a DigitalOcean droplet image
The system SHALL provide a Packer HCL template that builds a DigitalOcean snapshot based on Ubuntu 24.04 (LTS) x64 in the NYC3 region. The build droplet SHALL use the 8 GB Memory / 2 AMD vCPUs / 100 GB Disk size.

#### Scenario: Successful image build
- **WHEN** a developer runs `packer build` with a valid DigitalOcean API token
- **THEN** Packer creates a DigitalOcean snapshot named with a version identifier and timestamp

#### Scenario: Build fails without API token
- **WHEN** `packer build` runs without `DIGITALOCEAN_TOKEN` set
- **THEN** the build fails immediately with a clear error message

### Requirement: Image includes Node.js LTS
The image SHALL have Node.js LTS (v22.x or latest LTS at build time) installed via NodeSource or nvm, with npm available globally.

#### Scenario: Node.js available after deploy
- **WHEN** a user SSH-connects to a deployed droplet
- **THEN** `node --version` returns the installed LTS version and `npm --version` returns a valid version

### Requirement: Image includes Claude Code CLI
The image SHALL have `@anthropic-ai/claude-code` installed globally via npm.

#### Scenario: Claude CLI available after deploy
- **WHEN** a user SSH-connects to a deployed droplet
- **THEN** `claude --version` returns the installed version

### Requirement: Image includes Bun
The image SHALL have Bun installed as an alternative JavaScript runtime and package manager.

#### Scenario: Bun available after deploy
- **WHEN** a user SSH-connects to a deployed droplet
- **THEN** `bun --version` returns the installed version

### Requirement: Image includes git and essential build tools
The image SHALL have git, build-essential, curl, wget, and python3 pre-installed.

#### Scenario: Git available after deploy
- **WHEN** a user SSH-connects to a deployed droplet
- **THEN** `git --version` returns a valid version

### Requirement: Image includes tmux for session persistence
The image SHALL have tmux pre-installed so SSH sessions can survive connection drops.

#### Scenario: Tmux available after deploy
- **WHEN** a user SSH-connects to a deployed droplet
- **THEN** `tmux -V` returns a valid version

### Requirement: Swap file configured
The image SHALL have a 2GB swap file configured and enabled to handle memory spikes during package installation.

#### Scenario: Swap active after deploy
- **WHEN** a user runs `swapon --show` on the droplet
- **THEN** output shows a 2GB swap file is active
