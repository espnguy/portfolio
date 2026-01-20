# HashiCorp Vault — Secrets Management Demo

Demonstrates centralized secrets management using HashiCorp Vault with a Flask application, replacing environment variable credential injection with dynamic secrets retrieval.

## Architecture

```
┌─────────────────────────────────────────────────┐
│                  Docker Compose                  │
│                                                  │
│  ┌──────────┐    ┌─────────────┐   ┌─────────┐  │
│  │  Flask   │───▶│    Vault    │   │  Vault  │  │
│  │   App    │    │  (KV v2)    │◀──│  Init   │  │
│  └──────────┘    └─────────────┘   └─────────┘  │
│   port 5000          port 8200                   │
└─────────────────────────────────────────────────┘
```

**Vault** stores secrets at `secret/myapp/config`. The Flask app authenticates via token (AppRole in production) and reads secrets at runtime — no credentials in environment variables or Docker images.

## Security Controls Demonstrated

| Control | Implementation |
|---------|----------------|
| Least-privilege access | `myapp-policy.hcl` restricts reads to `secret/data/myapp/*` only |
| Secret rotation support | KV v2 maintains version history — rotate without downtime |
| No hardcoded secrets | App reads from Vault at runtime, never from env/config files |
| AppRole authentication | Production-ready auth method configured (role: `myapp`) |
| Short-lived tokens | AppRole tokens TTL: 1h / max 4h |

## Project Structure

```
07-hashicorp-vault/
├── docker-compose.yml          # Vault + init + app services
├── vault/
│   └── policies/
│       └── myapp-policy.hcl    # Least-privilege Vault policy
└── app/
    ├── app.py                  # Flask app reading secrets from Vault
    ├── requirements.txt
    └── Dockerfile
```

## Usage

```bash
# Start all services
docker compose up -d

# Wait ~15 seconds for vault-init to complete, then:
curl http://localhost:5000/config
# Returns: db_host, db_user, api_key_set (not the actual values)

# Access Vault UI
open http://localhost:8200
# Token: dev-root-token

# Read secrets directly via CLI
docker exec vault-dev vault kv get -token=dev-root-token secret/myapp/config

# Rotate a secret
docker exec vault-dev vault kv patch -token=dev-root-token secret/myapp/config \
  api_key=new-rotated-key-$(date +%s)

# Clean up
docker compose down -v
```

## Production Considerations

- Replace `VAULT_DEV_ROOT_TOKEN_ID` with a proper unseal key setup (or Vault Enterprise auto-unseal via Azure Key Vault / GCP KMS)
- Use AppRole or Kubernetes auth method instead of root token
- Enable audit logging: `vault audit enable file file_path=/vault/logs/audit.log`
- Configure Vault HA with integrated Raft storage for resilience

## Related Resume Experience

This pattern mirrors how secrets are managed at Global Payments — HashiCorp Vault centrally manages credentials across AWS, Azure, and GCP environments, eliminating credential sprawl and enabling secret rotation without redeployment.
