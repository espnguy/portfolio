# Mustafa S — DevSecOps Portfolio

Senior DevSecOps Engineer with 8+ years operating cloud infrastructure across AWS, Azure, and GCP in regulated, PCI DSS environments. This repository captures hands-on implementations of the tools and practices I work with daily.

---

## Projects

### Infrastructure as Code

| # | Project | Stack | Highlights |
|---|---------|-------|-----------|
| [01](01-terraform-azure-basics/) | Terraform — Azure Basics | Terraform, Azure | Resource Group, providers, variables, outputs |
| [03](03-terraform-azure-container-deployment/) | Terraform — Azure Container Deployment | Terraform, ACR, App Service | ACR + App Service Plan + Web App for Containers, Checkov scan |
| [12](12-terraform-aws/) | Terraform — AWS Multi-Cloud Baseline | Terraform, AWS | VPC, NAT gateways, ALB, tiered security groups, least-privilege IAM, VPC flow logs, encrypted + TLS-only S3 |

### CI/CD Pipelines

| # | Project | Stack | Highlights |
|---|---------|-------|-----------|
| [02](02-github-actions/) | GitHub Actions CI/CD | GitHub Actions, Python, Docker | Unit tests, Docker build, Snyk scan, Trivy scan |
| [13](13-azure-devops/) | Azure DevOps Pipeline | Azure DevOps, ACR, App Service | 5-stage pipeline, approval gate, slot swap blue/green deploy |

### Security & Compliance

| # | Project | Stack | Highlights |
|---|---------|-------|-----------|
| [08](08-devsecops-pipeline/) | DevSecOps Security Pipeline | Gitleaks, Snyk, Trivy, Checkov | 4-stage shift-left: secrets → SAST → container → IaC |
| [07](07-hashicorp-vault/) | HashiCorp Vault Secrets Management | Vault, Docker, Python | KV v2, least-privilege policy, AppRole auth, no env-var secrets |
| [11](11-pci-compliance/) | PCI DSS Compliance-as-Code | Checkov, OPA/Conftest, GitHub Actions | PCI DSS v4.0 control mapping, weekly audit evidence artifacts |

### Containers & Orchestration

| # | Project | Stack | Highlights |
|---|---------|-------|-----------|
| [04](04-docker-compose/) | Docker Compose — Microservices | Docker Compose, Flask, Redis | Web + worker + Redis, async job processing, hardened Dockerfiles |
| [06](06-kubernetes-helm/) | Kubernetes — Helm Chart | Helm, Kubernetes | Flask deployment, service, ingress, configurable replicas |

### Observability

| # | Project | Stack | Highlights |
|---|---------|-------|-----------|
| [09](09-observability/) | Prometheus + Grafana Stack | Prometheus, Grafana, Flask | SLO-based alerting rules, pre-built dashboard, P95 latency tracking |

### Configuration Management & Automation

| # | Project | Stack | Highlights |
|---|---------|-------|-----------|
| [10](10-ansible/) | Ansible — Config Management | Ansible | Security baseline, Docker role, monitoring agent, SSH hardening |
| [05](05-automation-scripts/) | Automation Scripts | Python | File scanner, JSON reporting, CLI tooling |

---

## Skills Covered

**Cloud:** AWS · Azure · GCP

**IaC & Automation:** Terraform · Ansible · Python · Bash · PowerShell

**CI/CD:** GitHub Actions · Azure DevOps

**Security:** Snyk · Checkov · Trivy · Gitleaks · HashiCorp Vault · OPA/Conftest

**Containers:** Docker · Docker Compose · Kubernetes · Helm

**Observability:** Prometheus · Grafana

**Compliance:** PCI DSS v4.0 controls mapped to IaC and container policies

---

**Mustafa S** — Senior DevSecOps Engineer  
GitHub: [github.com/espnguy](https://github.com/espnguy)
