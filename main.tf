# Data sources
data "aws_ami" "wordpress" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

data "aws_region" "current" {}

# Local values
locals {
  name_prefix = "wordpress"
  
  common_tags = {
    Project     = "WordPress"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Networking Module
module "networking" {
  source = "./modules/networking"
  
  name_prefix          = local.name_prefix
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidrs = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  db_subnet_cidrs     = var.db_subnet_cidrs
  availability_zones  = var.availability_zones
}

# Security Module
module "security" {
  source = "./modules/security"
  
  name_prefix = local.name_prefix
  vpc_id      = module.networking.vpc_id
  vpc_cidr    = var.vpc_cidr
}

# Database Module
module "database" {
  source = "./modules/database"
  
  name_prefix           = local.name_prefix
  db_instance_class     = var.db_instance_class
  database_subnet_ids   = module.networking.database_subnet_ids
  rds_security_group_id = module.security.rds_security_group_id
  availability_zone     = var.availability_zones[0]
  common_tags           = local.common_tags
}

# ACM Certificate for ALB
resource "aws_acm_certificate" "wordpress" {
  domain_name       = "dev.infraadvancesolutions.site"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-certificate"
  })
}

# Load Balancer Module
module "loadbalancer" {
  source = "./modules/loadbalancer"
  
  name_prefix           = local.name_prefix
  alb_security_group_id = module.security.alb_security_group_id
  public_subnet_ids     = module.networking.public_subnet_ids
  vpc_id                = module.networking.vpc_id
  certificate_arn       = aws_acm_certificate.wordpress.arn
  common_tags           = local.common_tags
}

# Compute Module
module "compute" {
  source = "./modules/compute"
  
  name_prefix             = local.name_prefix
  ami_id                  = data.aws_ami.wordpress.id
  instance_type           = var.instance_type
  ec2_security_group_id   = module.security.ec2_security_group_id
  instance_profile_name   = module.security.ec2_instance_profile_name
  db_endpoint             = module.database.db_endpoint
  secret_arn              = module.database.secret_arn
  aws_region              = data.aws_region.current.name
  private_subnet_ids      = module.networking.private_subnet_ids
  target_group_arn        = module.loadbalancer.target_group_arn
  min_size                = var.min_size
  max_size                = var.max_size
  desired_capacity        = var.desired_capacity
  common_tags             = local.common_tags
}

# CDN Module
module "cdn" {
  source = "./modules/cdn"
  
  providers = {
    aws.us_east_1 = aws.us_east_1
  }
  
  name_prefix   = local.name_prefix
  domain_name   = "dev.infraadvancesolutions.site"
  alb_dns_name  = module.loadbalancer.alb_dns_name
  common_tags   = local.common_tags
}
