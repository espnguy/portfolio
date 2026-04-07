# Azure DevOps — Multi-Stage CI/CD Pipeline

Azure DevOps YAML pipeline (`azure-pipelines.yml`) implementing a 5-stage CI/CD workflow with security scanning gates, manual approval before production, and a blue/green slot swap deployment strategy.

## Pipeline Stages

```
SecurityScan ──▶ Build ──▶ DeployStaging ──▶ SmokeTest ──▶ DeployProduction
                                                              (approval gate)
```

| Stage | What happens |
|-------|-------------|
| **SecurityScan** | Snyk dependency scan + Checkov IaC scan (parallel jobs) |
| **Build** | Python unit tests with coverage + Docker image build & push to ACR |
| **DeployStaging** | Container deployed to Azure App Service staging slot |
| **SmokeTestStaging** | `/health` endpoint health check — must return HTTP 200 |
| **DeployProduction** | Manual approval in Azure DevOps → slot swap (staging → production) |

## Deployment Strategy: Slot Swap (Blue/Green)

The pipeline deploys to a **staging slot** first, runs a smoke test, then swaps staging to production. This provides:
- Zero-downtime deployments
- Instant rollback (swap back) if issues are detected post-deploy
- Warm production slot before traffic hits it

## Triggers

- **Push to `main`** — full pipeline including staging deploy
- **Push to `release/*`** — full pipeline
- **Pull Request to `main`** — SecurityScan + Build only (no deploy)

## Required Azure DevOps Service Connections

| Connection | Type | Purpose |
|------------|------|---------|
| `snyk-service-connection` | Snyk | Dependency scanning |
| `acr-service-connection` | Docker Registry | Push images to ACR |
| `azure-service-connection` | Azure Resource Manager | Deploy to App Service |

## Approval Gate

The `production` environment in Azure DevOps is configured with a **required reviewer** approval gate. Deployment to production is blocked until an authorized approver clicks "Approve" in the Azure DevOps UI — providing the manual change control required in regulated environments (PCI DSS Change Management — Req 6.5).

## Project Structure

```
13-azure-devops/
├── azure-pipelines.yml     # Full 5-stage pipeline definition
└── app/
    ├── main.py
    ├── requirements.txt
    └── Dockerfile
```
