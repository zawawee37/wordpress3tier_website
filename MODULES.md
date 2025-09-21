# 🧩 Terraform Modules Documentation

## 📖 Overview
This project uses a modular architecture with 6 specialized modules for better maintainability and reusability.

## 🏗️ Module Architecture

```
modules/
├── networking/     # VPC, subnets, NAT gateway
├── security/       # Security groups, IAM roles
├── database/       # RDS, Secrets Manager
├── compute/        # EC2, Auto Scaling Group
├── loadbalancer/   # ALB, target groups
└── cdn/           # CloudFront, SSL certificates
```

## 📦 Module Details

### 1. Networking Module
**Purpose**: Creates VPC and networking infrastructure

**Resources**:
- VPC with custom CIDR
- Public subnets (2 AZs)
- Private subnets (2 AZs) 
- Database subnets (2 AZs)
- Internet Gateway
- NAT Gateway (single for cost optimization)
- Route tables and associations

**Inputs**:
```hcl
vpc_cidr              = "10.0.0.0/16"
availability_zones    = ["ap-southeast-1a", "ap-southeast-1b"]
public_subnet_cidrs   = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs  = ["10.0.3.0/24", "10.0.4.0/24"]
db_subnet_cidrs       = ["10.0.5.0/24", "10.0.6.0/24"]
```

**Outputs**:
- `vpc_id`
- `public_subnet_ids`
- `private_subnet_ids`
- `database_subnet_ids`
- `nat_gateway_ips`

### 2. Security Module
**Purpose**: Manages security groups and IAM resources

**Resources**:
- ALB security group (HTTP/HTTPS)
- EC2 security group (ALB traffic only)
- RDS security group (MySQL from EC2)
- IAM role for EC2 instances
- IAM instance profile
- IAM policies for Secrets Manager and SSM

**Inputs**:
```hcl
vpc_id = module.networking.vpc_id
```

**Outputs**:
- `alb_security_group_id`
- `ec2_security_group_id`
- `rds_security_group_id`
- `ec2_instance_profile_name`

### 3. Database Module
**Purpose**: Creates RDS instance with secure credential management

**Resources**:
- RDS MySQL 8.0 instance
- DB subnet group
- Random password generator
- Secrets Manager secret
- Secret version with credentials

**Inputs**:
```hcl
db_subnet_group_name = "wordpress-db-subnet-group"
db_subnet_ids        = module.networking.database_subnet_ids
vpc_security_group_ids = [module.security.rds_security_group_id]
```

**Outputs**:
- `db_endpoint`
- `db_port`
- `secret_arn`

### 4. Compute Module
**Purpose**: Manages EC2 instances and Auto Scaling

**Resources**:
- Launch Template with user data
- Auto Scaling Group
- User data script with Secrets Manager integration

**Inputs**:
```hcl
vpc_security_group_ids = [module.security.ec2_security_group_id]
subnet_ids            = module.networking.private_subnet_ids
target_group_arns     = [module.loadbalancer.target_group_arn]
iam_instance_profile  = module.security.ec2_instance_profile_name
```

**Outputs**:
- `launch_template_id`
- `autoscaling_group_arn`

### 5. Load Balancer Module
**Purpose**: Creates Application Load Balancer

**Resources**:
- Application Load Balancer
- Target Group with health checks
- HTTPS Listener with SSL certificate

**Inputs**:
```hcl
vpc_id            = module.networking.vpc_id
subnet_ids        = module.networking.public_subnet_ids
security_group_id = module.security.alb_security_group_id
certificate_arn   = aws_acm_certificate.wordpress.arn
```

**Outputs**:
- `alb_dns_name`
- `alb_zone_id`
- `target_group_arn`

### 6. CDN Module
**Purpose**: Creates CloudFront distribution with SSL

**Resources**:
- ACM Certificate (us-east-1 for CloudFront)
- CloudFront Distribution
- Custom domain configuration

**Inputs**:
```hcl
domain_name     = "dev.infraadvancesolutions.site"
alb_dns_name    = module.loadbalancer.alb_dns_name
```

**Outputs**:
- `cloudfront_domain_name`
- `cloudfront_distribution_id`
- `certificate_arn`

## 🔄 Module Dependencies

```mermaid
graph TD
    A[networking] --> B[security]
    A --> C[database]
    A --> D[loadbalancer]
    B --> E[compute]
    B --> C
    B --> D
    D --> F[cdn]
    D --> E
```

## 🎯 Module Benefits

### Separation of Concerns
- Each module handles specific infrastructure components
- Clear boundaries and responsibilities
- Easier debugging and maintenance

### Reusability
- Modules can be reused across environments
- Parameterized for different configurations
- Version controlled independently

### Team Collaboration
- Different teams can work on different modules
- Parallel development possible
- Clear interfaces between modules

### Testing
- Individual modules can be tested separately
- Easier to validate specific functionality
- Reduced blast radius for changes

## 🔧 Usage Examples

### Using Individual Modules
```hcl
module "networking" {
  source = "./modules/networking"
  
  vpc_cidr            = "10.0.0.0/16"
  availability_zones  = ["us-west-2a", "us-west-2b"]
  # ... other variables
}

module "security" {
  source = "./modules/security"
  
  vpc_id = module.networking.vpc_id
  # ... other variables
}
```

### Cross-Environment Usage
```hcl
# Development
module "dev_networking" {
  source = "./modules/networking"
  
  environment = "dev"
  vpc_cidr    = "10.0.0.0/16"
}

# Production
module "prod_networking" {
  source = "./modules/networking"
  
  environment = "prod"
  vpc_cidr    = "10.1.0.0/16"
}
```

## 📝 Module Development Guidelines

### File Structure
```
modules/example/
├── main.tf        # Main resources
├── variables.tf   # Input variables
├── outputs.tf     # Output values
└── README.md      # Module documentation
```

### Best Practices
1. **Use descriptive variable names**
2. **Provide default values where appropriate**
3. **Add validation rules for inputs**
4. **Document all variables and outputs**
5. **Use consistent naming conventions**
6. **Tag all resources appropriately**

### Variable Validation Example
```hcl
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
  
  validation {
    condition = contains([
      "t3.micro", "t3.small", "t3.medium"
    ], var.instance_type)
    error_message = "Instance type must be t3.micro, t3.small, or t3.medium."
  }
}
```

## 🔍 Module Testing

### Validation
```bash
# Validate all modules
terraform validate

# Validate specific module
terraform validate modules/networking/
```

### Planning
```bash
# Plan with specific module changes
terraform plan -target=module.networking
```

### Formatting
```bash
# Format all modules
terraform fmt -recursive modules/
```

## 📊 Module Metrics

| Module | Resources | Lines of Code | Complexity |
|--------|-----------|---------------|------------|
| networking | 12 | ~150 | Medium |
| security | 8 | ~200 | High |
| database | 5 | ~100 | Low |
| compute | 3 | ~80 | Medium |
| loadbalancer | 4 | ~70 | Low |
| cdn | 3 | ~90 | Medium |

## 🚀 Future Enhancements

### Planned Improvements
- [ ] Add monitoring module (CloudWatch, alarms)
- [ ] Add backup module (automated snapshots)
- [ ] Add logging module (centralized logging)
- [ ] Add WAF module (web application firewall)
- [ ] Add CI/CD integration examples

### Module Versioning
Consider implementing module versioning for production use:
```hcl
module "networking" {
  source  = "git::https://github.com/company/terraform-modules.git//networking?ref=v1.0.0"
  # ... variables
}
```
