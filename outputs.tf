# Networking outputs
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.networking.private_subnet_ids
}

output "database_subnet_ids" {
  description = "IDs of the database subnets"
  value       = module.networking.database_subnet_ids
}

output "nat_gateway_ips" {
  description = "Elastic IPs of the NAT Gateways"
  value       = module.networking.nat_gateway_ips
}

# Load Balancer outputs
output "alb_dns_name" {
  description = "DNS name of the load balancer"
  value       = module.loadbalancer.alb_dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the load balancer"
  value       = module.loadbalancer.alb_zone_id
}

# Database outputs
output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = module.database.db_endpoint
  sensitive   = true
}

output "rds_port" {
  description = "RDS instance port"
  value       = module.database.db_port
}

# CloudFront outputs
output "cloudfront_distribution_id" {
  description = "CloudFront Distribution ID"
  value       = module.cdn.cloudfront_distribution_id
}

output "cloudfront_domain_name" {
  description = "CloudFront Distribution domain name"
  value       = module.cdn.cloudfront_domain_name
}

output "cloudfront_certificate_arn" {
  description = "CloudFront ACM certificate ARN"
  value       = module.cdn.cloudfront_certificate_arn
}

# Certificate outputs
output "certificate_arn" {
  description = "ACM Certificate ARN"
  value       = aws_acm_certificate.wordpress.arn
}

output "certificate_domain_validation_options" {
  description = "Certificate domain validation options"
  value       = aws_acm_certificate.wordpress.domain_validation_options
}

# Website URL
output "website_url" {
  description = "Website URL"
  value       = "https://dev.infraadvancesolutions.site"
}
