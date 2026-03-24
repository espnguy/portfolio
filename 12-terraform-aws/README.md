# Terraform — AWS Multi-Cloud Baseline

Terraform configuration provisioning a secure AWS network foundation: VPC with public/private subnets across two AZs, tiered security groups, IAM instance role (no hardcoded credentials), and an encrypted private S3 bucket. Complements the Azure projects to demonstrate multi-cloud IaC capability.

## Resources Provisioned

| Resource | Purpose |
|----------|---------|
| VPC | Isolated network, DNS enabled |
| Public Subnets (×2) | ALB / bastion tier — one per AZ |
| Private Subnets (×2) | App / database tier — one per AZ |
| Internet Gateway | Public subnet egress |
| Route Tables | Public → IGW, private → (NAT, not provisioned here) |
| Security Group: web | HTTPS (443) inbound from internet |
| Security Group: app | Port 5000 inbound from web SG only |
| IAM Role + Instance Profile | EC2 assumes role — no access keys needed |
| IAM Policy Attachment | SSM managed instance core (no SSH bastion required) |
| S3 Bucket | KMS-encrypted, versioned, all public access blocked |

## Security Decisions

- **No SSH inbound** — EC2 instances connect via AWS Systems Manager Session Manager (SSM), eliminating bastion host and port 22 exposure
- **No hardcoded credentials** — EC2 instances use IAM instance roles via instance profile
- **S3: KMS encryption + public access block** — all four public access block settings enabled
- **Security group chaining** — app SG allows only traffic from web SG, not `0.0.0.0/0`

## Usage

```bash
# Authenticate (use IAM role or environment variables — never hardcode)
export AWS_PROFILE=your-profile

terraform init
terraform plan -var="environment=dev"
terraform apply -var="environment=dev"

terraform destroy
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
