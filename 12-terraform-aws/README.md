# Terraform — AWS Multi-Cloud Baseline

Terraform configuration provisioning a secure AWS network foundation: VPC with public/private subnets across two AZs, NAT gateways, an ALB, tiered security groups, IAM instance role (no hardcoded credentials, least-privilege scoped policy), VPC flow logs, and an encrypted private S3 bucket with a TLS-only bucket policy. Complements the Azure projects to demonstrate multi-cloud IaC capability.

## Architecture

```
                              ┌─────────────────────┐
                Internet ───► │  Internet Gateway    │
                              └──────────┬───────────┘
                                         │
                    ┌────────────────────┴────────────────────┐
                    │                  VPC (10.0.0.0/16)       │
                    │                                          │
                    │   ┌─────────── AZ-a ───────┐  ┌── AZ-b ──┐
                    │   │  Public Subnet          │  │ Public   │
                    │   │  ┌───────────────────┐  │  │ Subnet   │
                    │   │  │  ALB (443, TLS)    │◄─┼──┼──────┐  │
                    │   │  └─────────┬──────────┘  │  │      │  │
                    │   │        NAT GW             │  │  NAT GW │
                    │   └────────────┼───────────────┘  └───┼───┘
                    │                │                      │
                    │   ┌────────────▼──────────┐  ┌────────▼──┐
                    │   │  Private Subnet         │  │ Private   │
                    │   │  App tier (:5000)       │  │ Subnet    │
                    │   │  ← web SG only          │  │           │
                    │   └─────────────────────────┘  └───────────┘
                    │                                          │
                    └──────────────────────────────────────────┘
                              │
                    VPC Flow Logs → CloudWatch Logs
                              │
                    EC2 (app tier) ──IAM role──► S3 (KMS, TLS-only, versioned)
                       (SSM only — no SSH, no bastion, no hardcoded creds)
```

## Resources Provisioned

| Resource | Purpose |
|----------|---------|
| VPC | Isolated network, DNS enabled |
| Public Subnets (×2) | ALB / NAT tier — one per AZ |
| Private Subnets (×2) | App / database tier — one per AZ |
| Internet Gateway | Public subnet ingress/egress |
| NAT Gateway (×2, toggleable) | Private subnet outbound internet access |
| Route Tables | Public → IGW; private → NAT (per AZ) |
| VPC Flow Logs → CloudWatch | Network traffic visibility/audit |
| Application Load Balancer | Terminates HTTPS (443), forwards to app tier |
| Target Group | Health-checked app tier (`:5000`) |
| Security Group: web | HTTPS (443) inbound from internet |
| Security Group: app | Port 5000 inbound from web SG only |
| IAM Role + Instance Profile | EC2 assumes role — no access keys needed |
| IAM Policy: SSM managed | Session Manager access (no SSH bastion required) |
| IAM Policy: scoped S3 | Least-privilege read/write to this app's bucket only |
| S3 Bucket | KMS-encrypted, versioned, all public access blocked, TLS-only |

## Security Decisions

- **No SSH inbound** — EC2 instances connect via AWS Systems Manager Session Manager (SSM), eliminating bastion host and port 22 exposure
- **No hardcoded credentials** — EC2 instances use IAM instance roles via instance profile
- **Least privilege, not just managed policies** — a scoped custom policy grants access to only this app's S3 bucket, rather than relying solely on a broad AWS-managed policy
- **S3: KMS encryption + public access block + TLS-only policy** — all four public access block settings enabled, plus an explicit deny on any non-TLS request
- **Security group chaining** — app SG allows only traffic from web SG, not `0.0.0.0/0`
- **VPC Flow Logs enabled** — all traffic logged to CloudWatch for audit/troubleshooting
- **Private subnet egress via NAT, not public exposure** — app tier can reach the internet outbound (e.g. for patching) without being directly reachable inbound

## Azure Equivalents

| This repo (AWS) | Azure equivalent |
|---|---|
| VPC | Virtual Network (VNet) |
| Internet Gateway | *(implicit in VNet's internet routing)* |
| NAT Gateway | Azure NAT Gateway |
| Application Load Balancer + (WAF, not yet provisioned) | Application Gateway (with WAF SKU) |
| Security Groups | Network Security Groups (NSGs) |
| IAM Role + Instance Profile | Managed Identity |
| Systems Manager Session Manager | Azure Bastion / Run Command |
| S3 (KMS-encrypted) | Blob Storage (with Storage Service Encryption) |
| VPC Flow Logs → CloudWatch | NSG Flow Logs → Log Analytics |
| CloudWatch | Azure Monitor / Application Insights |

## Known Gaps / Next Steps

- No compute provisioned yet (EC2/ASG) — the ALB target group has nothing registered
- No AWS WAF attached to the ALB — SG allows 443 broadly, but there's no L7 inspection yet
- No CloudFront in front of the ALB — direct-to-ALB only
- State is local by default — see the commented `backend "s3"` block in `providers.tf` for remote state

## Usage

```bash
# Authenticate (use IAM role or environment variables — never hardcode)
export AWS_PROFILE=your-profile

terraform init
terraform plan -var="environment=dev"
terraform apply -var="environment=dev"

terraform destroy
```

To skip NAT gateways (saves ~$32/mo per gateway) for a no-egress-needed demo:

```bash
terraform apply -var="environment=dev" -var="enable_nat_gateway=false"
```

## Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `aws_region` | `us-east-1` | Deployment region |
| `project_name` | `portfolio-demo` | Resource name prefix |
| `environment` | `dev` | Environment tag |
| `vpc_cidr` | `10.0.0.0/16` | VPC CIDR block |
| `public_subnet_cidrs` | `[10.0.1.0/24, 10.0.2.0/24]` | Public subnets per AZ |
| `private_subnet_cidrs` | `[10.0.10.0/24, 10.0.11.0/24]` | Private subnets per AZ |
| `enable_nat_gateway` | `true` | Provision NAT gateways for private subnet egress |
| `acm_certificate_arn` | `""` | ACM cert ARN for the ALB's HTTPS listener (listener skipped if empty) |
