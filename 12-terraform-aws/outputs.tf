output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = aws_subnet.private[*].id
}

output "web_security_group_id" {
  description = "ID of the web tier security group"
  value       = aws_security_group.web.id
}

output "app_security_group_id" {
  description = "ID of the app tier security group"
  value       = aws_security_group.app.id
}

output "iam_instance_profile_name" {
  description = "EC2 instance profile name for app tier"
  value       = aws_iam_instance_profile.app.name
}

output "artifacts_bucket_name" {
  description = "Name of the S3 artifacts bucket"
  value       = aws_s3_bucket.artifacts.bucket
}

output "alb_dns_name" {
  description = "Public DNS name of the ALB"
  value       = aws_lb.web.dns_name
}

output "alb_target_group_arn" {
  description = "ARN of the app tier target group — attach instances/ASG to this"
  value       = aws_lb_target_group.app.arn
}

output "nat_gateway_ids" {
  description = "IDs of the NAT gateways (empty list if enable_nat_gateway = false)"
  value       = aws_nat_gateway.main[*].id
}

output "vpc_flow_log_group" {
  description = "CloudWatch Log Group name for VPC flow logs"
  value       = aws_cloudwatch_log_group.vpc_flow_logs.name
}
