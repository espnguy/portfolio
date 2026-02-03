# DevSecOps Security Pipeline

End-to-end GitHub Actions pipeline that embeds security scanning at every stage of the build — before code reaches production. Implements a "shift-left" security model with four sequential gates.

## Pipeline Architecture

```
Push / PR
    │
    ▼
┌─────────────────────┐
│  Stage 1: Secrets   │  Gitleaks — full git history scan
│  Detection          │
└──────────┬──────────┘
           │
    ┌──────┴──────────┐
    ▼                 ▼
┌──────────┐    ┌──────────────┐
│ Stage 2: │    │  Stage 4:    │
│ SAST +   │    │  IaC Scan    │  Checkov (Dockerfile, Terraform)
│ Deps     │    │  (Checkov)   │
│ (Snyk)   │    └──────────────┘
└────┬─────┘
     │
     ▼
┌──────────────────────┐
│  Stage 3: Container  │  Trivy + Snyk container scan
│  Image Scan          │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│  Stage 5: Build      │  Final image — all gates passed
└──────────────────────┘
```

## Security Stages

| Stage | Tool | What it catches |
|-------|------|-----------------|
| Secrets detection | Gitleaks | Hardcoded API keys, tokens, passwords in git history |
| Dependency scan | Snyk | Known CVEs in Python packages |
| Container scan | Trivy + Snyk | OS-level CVEs, misconfigs in Docker image |
| IaC scan | Checkov | Dockerfile/Terraform security misconfigurations |

All results upload to **GitHub Security tab** (SARIF format) for centralized visibility.

## Results & Findings

Findings surface in the GitHub **Security → Code Scanning** tab. Each finding includes:
- Severity (Critical / High / Medium / Low)
- CWE / CVE identifier
- File and line number
- Remediation guidance

## Configuration

### Required Secrets

| Secret | Purpose |
|--------|---------|
| `SNYK_TOKEN` | Snyk API token — [generate at app.snyk.io](https://app.snyk.io) |
| `GITHUB_TOKEN` | Auto-provided by GitHub Actions |

### Scheduled Scans

The pipeline runs nightly at 02:00 UTC (via `schedule: cron`) to catch newly disclosed CVEs against unchanged code — a common compliance requirement in PCI DSS environments.

## Project Structure

```
08-devsecops-pipeline/
├── .github/
│   └── workflows/
│       └── devsecops-pipeline.yml   # Full security pipeline
└── app/
    ├── main.py
    ├── requirements.txt
    └── Dockerfile
```
