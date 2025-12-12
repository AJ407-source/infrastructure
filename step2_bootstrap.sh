#!/usr/bin/env bash
set -euo pipefail

###############################################################################
# Step 2: Rocky Homelab Bootstrap (Git + Docker + Infrastructure Repo)
# Target OS: Rocky Linux 9.x
#
# WHAT THIS SCRIPT DOES:
# 1) Updates packages (patching baseline)
# 2) Installs Git (source control tool used everywhere in DevOps)
# 3) Installs Docker Engine from official repo (container runtime)
# 4) Enables + starts Docker service (so it survives reboots)
# 5) Grants current user Docker access (run docker without sudo)
# 6) Creates a standard "infrastructure repo" structure and commits it
#
# WHY THIS IS DEVOPS:
# - Repeatability: one script = consistent builds
# - Auditability: everything is explicit, logged, and version-controlled
# - Foundation for CI/CD, IaC, automation, and container deployments
###############################################################################

log() { echo -e "\n\033[1;32m[STEP2]\033[0m $*"; }
warn() { echo -e "\n\033[1;33m[WARN]\033[0m $*"; }

# Basic sanity checks
if [[ "${EUID}" -eq 0 ]]; then
  warn "You're running as root. In DevOps, we normally run bootstrap scripts as a normal user with sudo."
  warn "Continuing anyway, but Docker user permissions later won't help root."
fi

USER_NAME="${SUDO_USER:-$USER}"
HOME_DIR="$(getent passwd "$USER_NAME" | cut -d: -f6)"

log "1) Updating OS packages (security + stability baseline)"
# dnf = Rocky's package manager (like apt on Ubuntu)
# update = fetch + install latest updates from configured repos
sudo dnf -y update

log "2) Installing Git (version control: the backbone of DevOps workflows)"
# git = used for managing code, infra-as-code, pipelines, reviews, rollbacks
sudo dnf -y install git

log "Git version:"
git --version

log "3) Installing Docker Engine from Docker's official repository"
# Rocky doesn't include Docker CE in base repos by default.
# We add Docker's repo and install docker-ce packages from there.

log "3a) Removing any old docker packages (prevents conflicts)"
sudo dnf -y remove docker docker-client docker-client-latest docker-common docker-latest \
  docker-latest-logrotate docker-logrotate docker-engine || true

log "3b) Installing dnf plugins (needed for repo management)"
# dnf-plugins-core provides 'dnf config-manager'
sudo dnf -y install dnf-plugins-core

log "3c) Adding Docker CE repo (trusted package source for Docker)"
sudo dnf config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo

log "3d) Installing Docker components"
# docker-ce = Docker Engine
# docker-ce-cli = Docker command line client
# containerd.io = container runtime Docker uses under the hood
sudo dnf -y install docker-ce docker-ce-cli containerd.io

log "4) Enabling + starting Docker service"
# systemctl enable --now:
# - enable: start at boot
# - --now: start immediately
sudo systemctl enable --now docker

log "Docker service status (should be active/running):"
sudo systemctl --no-pager status docker | sed -n '1,12p' || true

log "5) Validating Docker works (hello-world test)"
# This tests: daemon is running + can pull an image + can run a container.
sudo docker run --rm hello-world || warn "Docker test failed. We'll debug if needed."

log "6) Allowing user '$USER_NAME' to run Docker without sudo"
# In DevOps, we avoid 'sudo docker' constantly.
# This adds the user to the 'docker' group.
sudo usermod -aG docker "$USER_NAME"

warn "IMPORTANT: Group changes require a new login shell."
warn "After this script ends: log out and back in OR run: newgrp docker"

log "7) Creating the Infrastructure repository skeleton"
INFRA_DIR="${HOME_DIR}/infrastructure"
mkdir -p "$INFRA_DIR"
cd "$INFRA_DIR"

if [[ ! -d .git ]]; then
  log "7a) Initializing git repo"
  git init
fi

log "7b) Creating standard DevOps repo structure"
mkdir -p ansible terraform docker scripts docs

log "7c) Creating README + basic docs"
cat > README.md <<'README'
# Infrastructure Repository (Rocky Homelab)

This repository stores Infrastructure-as-Code and automation for the Rocky homelab.

## Structure
- `ansible/`  - configuration management playbooks
- `terraform/` - infrastructure provisioning (cloud or local)
- `docker/`   - compose files, Dockerfiles, container stacks
- `scripts/`  - automation helpers (bash/python)
- `docs/`     - architecture notes, runbooks, troubleshooting

## Principles (Senior DevOps habits)
- Everything reproducible
- Everything version-controlled
- Small changes, frequent commits
- Logs + documentation as first-class citizens
README

cat > docs/BOOTSTRAP_NOTES.md <<'DOCS'
# Bootstrap Notes (Step 2)

What we installed:
- Git: version control for infra + app code
- Docker Engine: container runtime for repeatable deployments

Why it matters:
- Git enables change history, collaboration, and rollback.
- Docker enables consistent runtime environments across machines.

Next:
- Install docker compose plugin
- Create first docker compose stack
- Add a Makefile / task runner for repeatable commands
DOCS

log "7d) Committing repo structure"
git add .
git commit -m "Step 2: bootstrap infrastructure repo structure" || warn "Nothing to commit (maybe already committed)."

log "✅ Step 2 complete."
warn "Next actions:"
warn "1) Log out/in so docker group applies."
warn "2) Run: docker ps (without sudo) to confirm."
