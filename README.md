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
