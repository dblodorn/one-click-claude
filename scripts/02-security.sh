#!/bin/bash
set -euo pipefail

echo "==> Creating dev user with sudo access..."
useradd -m -s /bin/bash -G sudo dev
echo "dev ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/dev
chmod 440 /etc/sudoers.d/dev

echo "==> Configuring cloud-init to use dev as default user..."
cat > /etc/cloud/cloud.cfg.d/99-default-user.cfg << 'CLOUDINIT'
system_info:
  default_user:
    name: dev
    lock_passwd: true
    gecos: Development User
    groups: [sudo]
    sudo: ["ALL=(ALL) NOPASSWD:ALL"]
    shell: /bin/bash
CLOUDINIT

# Prepare .ssh directory for dev
mkdir -p /home/dev/.ssh
chmod 700 /home/dev/.ssh
chown -R dev:dev /home/dev/.ssh

echo "==> Creating first-boot SSH key sync and root lockdown service..."
# This runs on actual deploy (not during Packer build) via cloud-init runcmd
cat > /etc/cloud/cloud.cfg.d/99-sync-keys.cfg << 'KEYSYNC'
runcmd:
  - |
    # Copy SSH keys from root to dev user
    if [ -f /root/.ssh/authorized_keys ]; then
      cp /root/.ssh/authorized_keys /home/dev/.ssh/authorized_keys
      chmod 600 /home/dev/.ssh/authorized_keys
      chown dev:dev /home/dev/.ssh/authorized_keys
    fi
    # Now disable root SSH login
    sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
    systemctl restart sshd
KEYSYNC

echo "==> Hardening SSH configuration..."
# Don't disable root login here — that happens on first real boot via cloud-init runcmd above
# (During Packer build, root must be accessible for provisioning)
sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config
sed -i 's/^#\?ChallengeResponseAuthentication.*/ChallengeResponseAuthentication no/' /etc/ssh/sshd_config
sed -i 's/^#\?ClientAliveInterval.*/ClientAliveInterval 60/' /etc/ssh/sshd_config
sed -i 's/^#\?ClientAliveCountMax.*/ClientAliveCountMax 3/' /etc/ssh/sshd_config

# Ensure settings exist if not already in file
grep -q '^ClientAliveInterval' /etc/ssh/sshd_config || echo 'ClientAliveInterval 60' >> /etc/ssh/sshd_config
grep -q '^ClientAliveCountMax' /etc/ssh/sshd_config || echo 'ClientAliveCountMax 3' >> /etc/ssh/sshd_config

echo "==> Configuring UFW firewall..."
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw --force enable

echo "==> Installing and configuring fail2ban..."
apt-get install -y fail2ban
cat > /etc/fail2ban/jail.local << 'JAIL'
[sshd]
enabled = true
port = ssh
filter = sshd
maxretry = 5
bantime = 600
findtime = 600
JAIL
systemctl enable fail2ban
systemctl restart fail2ban

echo "==> Enabling unattended security upgrades..."
apt-get install -y unattended-upgrades
cat > /etc/apt/apt.conf.d/20auto-upgrades << 'AUTOUPGRADE'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
AUTOUPGRADE
systemctl enable unattended-upgrades

echo "==> Security hardening complete."
