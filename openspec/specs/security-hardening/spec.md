## ADDED Requirements

### Requirement: SSH key-only authentication
The system SHALL disable password-based SSH authentication. Only SSH key authentication SHALL be permitted.

#### Scenario: Password login rejected
- **WHEN** a user attempts to SSH with a password instead of a key
- **THEN** the connection is refused

#### Scenario: Key-based login succeeds
- **WHEN** a user SSH-connects with a valid key added via DigitalOcean
- **THEN** the connection succeeds and the user lands in the dev user's home directory

### Requirement: Root SSH login disabled
The system SHALL disable direct root login via SSH. The `dev` user with sudo access SHALL be the login target.

#### Scenario: Root login attempt
- **WHEN** a user attempts `ssh root@<droplet-ip>`
- **THEN** the connection is refused

### Requirement: UFW firewall enabled
The system SHALL enable UFW (Uncomplicated Firewall) allowing only SSH (port 22) inbound by default.

#### Scenario: SSH allowed through firewall
- **WHEN** UFW is active on the droplet
- **THEN** `ufw status` shows port 22/tcp ALLOW from anywhere

#### Scenario: Other ports blocked
- **WHEN** an external client attempts to connect to any port other than 22
- **THEN** the connection is refused by the firewall

### Requirement: Fail2ban installed and configured
The system SHALL have fail2ban installed and configured to ban IPs after 5 failed SSH attempts for 10 minutes.

#### Scenario: Brute force protection
- **WHEN** an IP address fails SSH authentication 5 times within 10 minutes
- **THEN** fail2ban bans that IP for 10 minutes

### Requirement: Unattended security upgrades enabled
The system SHALL have unattended-upgrades configured to automatically install security patches.

#### Scenario: Security updates auto-install
- **WHEN** a security update is available for an installed package
- **THEN** unattended-upgrades installs it automatically without user intervention

### Requirement: Non-root development user
The system SHALL create a `dev` user with sudo privileges. This user SHALL own the home directory and all development tooling.

#### Scenario: Dev user exists with sudo
- **WHEN** the droplet boots for the first time
- **THEN** the `dev` user exists, has a home directory at `/home/dev`, and can run `sudo` commands
