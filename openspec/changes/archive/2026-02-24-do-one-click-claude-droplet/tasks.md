## 1. Project Scaffolding

- [x] 1.1 Create project directory structure: `packer/`, `scripts/`, `config/`
- [x] 1.2 Add a README with build prerequisites (Packer, DigitalOcean API token) and usage instructions

## 2. Packer Template

- [x] 2.1 Create Packer HCL template (`packer/droplet.pkr.hcl`) targeting Ubuntu 24.04 LTS x64, NYC3, 8GB/2vCPU/100GB size, with DigitalOcean builder
- [x] 2.2 Add Packer variable definitions for DO API token, image name, and region
- [x] 2.3 Add shell provisioner blocks that invoke the setup scripts in order

## 3. Base System Setup Script

- [x] 3.1 Create `scripts/01-base-setup.sh`: apt update/upgrade, install build-essential, curl, wget, python3, git, tmux
- [x] 3.2 Configure 2GB swap file (create, format, enable, add to fstab)

## 4. Security Hardening Script

- [x] 4.1 Create `scripts/02-security.sh`: create `dev` user with sudo, copy SSH keys from root to dev
- [x] 4.2 Configure sshd: disable root login, disable password auth, set ClientAliveInterval 60 and ClientAliveCountMax 3
- [x] 4.3 Install and enable UFW with SSH-only rule (port 22)
- [x] 4.4 Install and configure fail2ban for SSH (5 attempts, 10 min ban)
- [x] 4.5 Enable unattended-upgrades for security patches

## 5. Development Tooling Script

- [x] 5.1 Create `scripts/03-tooling.sh`: install Node.js LTS (v22.x) via NodeSource
- [x] 5.2 Install Bun via official installer
- [x] 5.3 Install Claude Code CLI globally via npm (`npm install -g @anthropic-ai/claude-code`)
- [x] 5.4 Ensure all tooling is accessible from the `dev` user's PATH

## 6. First-Boot Setup

- [x] 6.1 Create `scripts/04-first-boot.sh`: first-login script that prompts for Anthropic API key, stores in `~/.claude/.credentials` with 600 permissions, exports in `.bashrc`
- [x] 6.2 Add git identity prompt (name, email) to the first-login script, with skip if already configured
- [x] 6.3 Create `~/projects` workspace directory owned by `dev`
- [x] 6.4 Wire first-login script into `.bash_profile` with a flag file (`~/.claude/.setup-done`) to skip on subsequent logins

## 7. iOS Terminal UX

- [x] 7.1 Create `config/motd` with quick-start guide showing Claude version, Node version, common commands, and `update-claude` alias
- [x] 7.2 Install MOTD file to `/etc/motd` during provisioning
- [x] 7.3 Add shell aliases to `dev` user's `.bashrc`: `update-claude`, `c` (claude shortcut), `projects` (cd ~/projects)
- [x] 7.4 Add tmux auto-attach logic to `.bash_profile`: attach to `main` session or create one if none exists (only for interactive SSH, not scp/sftp)

## 8. Build and Test

- [x] 8.1 Run `packer validate` to verify the template (requires Packer installed)
- [x] 8.2 Run `packer build` to create the droplet snapshot (requires DO API token)
- [x] 8.3 Deploy a test droplet from the snapshot and verify: SSH access as `dev`, Claude CLI works, git works, tmux auto-attach, MOTD displays, API key prompt on first login
- [x] 8.4 Test SSH from an iOS terminal app (Blink Shell or a-Shell) to verify the mobile experience
