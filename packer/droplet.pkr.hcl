packer {
  required_plugins {
    digitalocean = {
      version = ">= 1.4.1"
      source  = "github.com/digitalocean/digitalocean"
    }
  }
}

variable "do_api_token" {
  type      = string
  sensitive = true
  default   = env("DIGITALOCEAN_TOKEN")
}

variable "image_name" {
  type    = string
  default = "one-click-claude"
}

variable "region" {
  type    = string
  default = "nyc3"
}

source "digitalocean" "claude" {
  api_token     = var.do_api_token
  image         = "ubuntu-24-04-x64"
  region        = var.region
  size          = "s-2vcpu-8gb-amd"
  ssh_username  = "root"
  snapshot_name = "${var.image_name}-{{timestamp}}"
}

build {
  name    = "one-click-claude"
  sources = ["source.digitalocean.claude"]

  # Upload config files
  provisioner "file" {
    source      = "../config/motd"
    destination = "/tmp/motd"
  }

  # Base system setup
  provisioner "shell" {
    script = "../scripts/01-base-setup.sh"
  }

  # Security hardening
  provisioner "shell" {
    script = "../scripts/02-security.sh"
  }

  # Development tooling
  provisioner "shell" {
    script = "../scripts/03-tooling.sh"
  }

  # First-boot setup (installs login scripts)
  provisioner "shell" {
    script = "../scripts/04-first-boot.sh"
  }
}
