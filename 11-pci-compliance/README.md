# PCI DSS Compliance-as-Code

Automated PCI DSS v4.0 compliance scanning embedded directly into CI/CD pipelines using Checkov (IaC static analysis) and Conftest/OPA (policy-as-code enforcement). Scans run on every push and weekly for audit evidence collection.

## PCI DSS Requirement Coverage

| Requirement | Description | Tool | Checks |
|-------------|-------------|------|--------|
| Req 1 | Network Security Controls | Checkov | NSG deny-all, no unrestricted SSH/RDP |
| Req 2 | Secure Configurations | Checkov | AKS RBAC, storage public access disabled |
| Req 3 | Protect Stored Account Data | Checkov | Key Vault purge protection, secret expiry |
| Req 4 | Protect Data in Transit | Checkov + OPA | HTTPS-only, TLS 1.2+, no plaintext |
| Req 6 | Secure Systems & Software | Checkov + OPA | No root containers, no latest tags, resource limits |
| Req 7 | Restrict Access | OPA | Required labels, managed identity |
| Req 8 | Identify & Authenticate | Checkov | Azure AD integration, MSI over stored creds |
| Req 10 | Log & Monitor | Checkov + OPA | App Service logging, liveness probes |

## Project Structure

```
11-pci-compliance/
├── .github/
│   └── workflows/
│       └── compliance-scan.yml     # CI pipeline with audit artifact upload
├── checkov/
│   └── .checkov.yaml               # PCI DSS control IDs mapped to Checkov checks
└── conftest/
    └── policies/
        ├── kubernetes.rego          # OPA: K8s admission-style policies
        └── terraform.rego           # OPA: Terraform resource policies
```

## Compliance Evidence Workflow

Every scan run uploads a signed artifact (`pci-compliance-evidence-<sha>`) retained for 365 days — providing an automated audit trail equivalent to manual evidence collection. The weekly scheduled scan (Monday 06:00 UTC) ensures continuous compliance posture visibility between deployments.

This mirrors the evidence automation built at Global Payments that enabled 100% PCI DSS compliance across 3 consecutive audit cycles with 40+ embedded security controls.

## Running Locally

```bash
# Install tools
pip install checkov
brew install conftest   # or download binary from GitHub releases

# Checkov — Terraform scan
checkov -d ../03-terraform-azure-container-deployment --config-file checkov/.checkov.yaml

# Checkov — Dockerfile scan
checkov -d .. --framework dockerfile --config-file checkov/.checkov.yaml

# Conftest — K8s policy enforcement
helm template flask-app ../06-kubernetes-helm/flask-web-chart/ \
  | conftest test --policy conftest/policies/ -
```
