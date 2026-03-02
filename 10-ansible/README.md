# Ansible — Configuration Management

Ansible playbooks for configuring Linux servers in Azure with a security baseline, Docker runtime, and monitoring agent. Designed for idempotent, repeatable provisioning across web and worker node groups.

## Roles

| Role | Purpose |
|------|---------|
| `security-baseline` | UFW firewall, fail2ban, SSH hardening, unattended security upgrades, auditd |
| `docker` | Docker Engine installation, daemon hardening config, user group setup |
| `monitoring-agent` | Prometheus `node_exporter`, logrotate for app logs |

## Project Structure

```
10-ansible/
├── ansible.cfg               # SSH pipelining, fact caching, yaml output
├── inventory.ini             # web_servers + worker_nodes groups
├── site.yml                  # Master playbook — applies all roles
├── group_vars/
│   └── all.yml               # Shared variables (prometheus IP, deploy user)
└── roles/
    ├── security-baseline/
    │   ├── tasks/main.yml    # UFW, fail2ban, SSH hardening, auto-upgrades
    │   └── handlers/main.yml
    ├── docker/
    │   ├── tasks/main.yml    # Docker install + daemon.json hardening
    │   ├── handlers/main.yml
    │   └── defaults/main.yml
    └── monitoring-agent/
        └── tasks/main.yml    # node_exporter + logrotate
```

## Usage

```bash
# Check connectivity
ansible all -m ping

# Dry-run (check mode — no changes applied)
ansible-playbook site.yml --check --diff

# Apply full configuration
ansible-playbook site.yml

# Run only security baseline
ansible-playbook site.yml --tags security

# Target a single host
ansible-playbook site.yml --limit web01

# Apply to a specific group
ansible-playbook site.yml --limit docker_hosts
```

## Security Controls Applied

- **Firewall:** UFW enabled, deny-all inbound default, explicit allow for SSH (22), HTTP (80), HTTPS (443 — web tier only), and Prometheus scrape (9100 from monitoring subnet)
- **SSH hardening:** `PermitRootLogin no`, `PasswordAuthentication no`, `X11Forwarding no`
- **Brute-force protection:** fail2ban enabled
- **Auto-patching:** `unattended-upgrades` for security packages only (`-security` pocket)
- **Docker daemon:** `no-new-privileges`, userland-proxy disabled, log rotation configured
- **Login banner:** Legal warning on all SSH connections

## Prerequisites

```bash
pip install ansible
ansible-galaxy collection install community.general
```
