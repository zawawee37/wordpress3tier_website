# WordPress Infrastructure Deployment Manual

## 📋 Overview
This manual provides step-by-step instructions to deploy a cost-optimized, secure WordPress infrastructure on AWS using Terraform with modular architecture.

## 🏗️ Architecture Components
- **VPC**: Custom networking with public/private/database subnets
- **Security**: IAM roles, security groups, SSL certificates
- **Database**: RDS MySQL with AWS Secrets Manager
- **Compute**: Auto Scaling Group with Launch Templates
- **Load Balancer**: Application Load Balancer with HTTPS
- **CDN**: CloudFront with custom domain

## 💰 Cost Optimization
- **Single NAT Gateway**: $45/month savings
- **Single-AZ RDS**: $15/month savings
- **Total Monthly Cost**: ~$98-102 (60% savings vs standard deployment)

## 📁 Project Structure
```
Terraformlab/
├── main.tf                    # Root module
├── variables.tf               # Root variables
├── outputs.tf                 # Root outputs
├── terraform.tfvars          # Configuration values
├── provider.tf               # AWS provider
├── versions.tf               # Version constraints
└── modules/
    ├── networking/            # VPC, subnets, NAT
    ├── security/              # Security groups, IAM
    ├── database/              # RDS, Secrets Manager
    ├── compute/               # EC2, Auto Scaling
    ├── loadbalancer/          # ALB, target groups
    └── cdn/                   # CloudFront, certificates
```

## 🚀 Prerequisites

### 1. Install Required Tools
```bash
# Install Terraform
brew install terraform

# Install AWS CLI
brew install awscli

# Verify installations
terraform --version
aws --version
```

### 2. Configure AWS Credentials
```bash
# Configure AWS CLI
aws configure

# Required inputs:
# - AWS Access Key ID
# - AWS Secret Access Key
# - Default region: ap-southeast-1
# - Default output format: json
```

### 3. Domain Setup (Optional)
- Purchase domain from Route 53 or external provider
- Update `terraform.tfvars` with your domain name

## 📦 Deployment Steps

### Step 1: Clone/Download Project
```bash
# Create project directory
mkdir wordpress-infrastructure
cd wordpress-infrastructure

# Copy all files from the project structure above
```

### Step 2: Configure Variables
Edit `terraform.tfvars`:
```hcl
# Availability Zones (Singapore region)
availability_zones = ["ap-southeast-1a", "ap-southeast-1b"]

# VPC and Subnet Configuration
vpc_cidr              = "10.0.0.0/16"
public_subnet_cidrs   = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs  = ["10.0.3.0/24", "10.0.4.0/24"]
db_subnet_cidrs       = ["10.0.5.0/24", "10.0.6.0/24"]

# EC2 Configuration
instance_type = "t3.micro"  # Free tier eligible

# Auto Scaling Configuration
min_size         = 1
max_size         = 2
desired_capacity = 1

# Database credentials now managed by AWS Secrets Manager
```

### Step 3: Initialize Terraform
```bash
# Initialize Terraform
terraform init

# Validate configuration
terraform validate

# Format code
terraform fmt -recursive
```

### Step 4: Plan Deployment
```bash
# Review deployment plan
terraform plan

# Expected output:
# Plan: 45 to add, 0 to change, 0 to destroy
```

### Step 5: Deploy Infrastructure
```bash
# Deploy infrastructure
terraform apply

# Type 'yes' when prompted
# Deployment time: ~15-20 minutes
```

### Step 6: Verify Deployment
```bash
# Check outputs
terraform output

# Key outputs:
# - alb_dns_name: Load balancer URL
# - cloudfront_domain_name: CDN URL
# - website_url: Custom domain URL
```

## 🔧 Post-Deployment Configuration

### 1. WordPress Setup
1. Access WordPress via ALB DNS name or custom domain
2. Complete WordPress installation wizard
3. Database credentials are automatically retrieved from Secrets Manager

### 2. SSL Certificate Validation (if using custom domain)
1. Add CNAME records to your DNS provider
2. Use the validation records from terraform output
3. Wait for certificate validation (5-10 minutes)

### 3. CloudFront Cache Invalidation
```bash
# Get distribution ID from terraform output
DISTRIBUTION_ID=$(terraform output -raw cloudfront_distribution_id)

# Create cache invalidation
aws cloudfront create-invalidation \
  --distribution-id $DISTRIBUTION_ID \
  --paths "/*"
```

## 🔍 Monitoring & Maintenance

### Health Checks
```bash
# Check ALB health
aws elbv2 describe-target-health \
  --target-group-arn $(terraform output -raw target_group_arn)

# Check RDS status
aws rds describe-db-instances \
  --db-instance-identifier wordpress-db
```

### Scaling Operations
```bash
# Scale up instances
aws autoscaling update-auto-scaling-group \
  --auto-scaling-group-name wordpress-asg \
  --desired-capacity 2

# Scale down instances
aws autoscaling update-auto-scaling-group \
  --auto-scaling-group-name wordpress-asg \
  --desired-capacity 1
```

### Database Credentials
```bash
# Retrieve database credentials
aws secretsmanager get-secret-value \
  --secret-id wordpress-db-credentials \
  --query SecretString --output text | jq .
```

## 🛠️ Troubleshooting

### Common Issues

**1. Certificate Validation Timeout**
- Verify DNS records are correctly added
- Wait up to 30 minutes for propagation
- Check certificate status in ACM console

**2. WordPress Installation Issues**
- Verify security groups allow HTTP/HTTPS traffic
- Check target group health status
- Review EC2 instance logs via Systems Manager

**3. Database Connection Issues**
- Verify RDS instance is running
- Check security group rules for port 3306
- Confirm Secrets Manager permissions

### Useful Commands
```bash
# Check Terraform state
terraform state list

# Refresh state
terraform refresh

# Show specific resource
terraform state show aws_lb.main

# Import existing resource
terraform import aws_instance.example i-1234567890abcdef0
```

## 🔄 Updates & Modifications

### Updating Infrastructure
```bash
# Make changes to .tf files
# Plan changes
terraform plan

# Apply changes
terraform apply
```

### Adding New Modules
1. Create new module directory under `modules/`
2. Add module call in `main.tf`
3. Update variables and outputs as needed
4. Run `terraform init` to initialize new module

### Environment Management
```bash
# Create workspace for different environments
terraform workspace new staging
terraform workspace new production

# Switch between workspaces
terraform workspace select staging
```

## 🗑️ Cleanup

### Destroy Infrastructure
```bash
# Destroy all resources
terraform destroy

# Type 'yes' when prompted
# Cleanup time: ~10-15 minutes
```

### Manual Cleanup (if needed)
- Delete S3 buckets (if any)
- Remove Route 53 records
- Delete CloudWatch logs
- Remove Secrets Manager secrets

## 📊 Cost Monitoring

### Monthly Cost Breakdown
- **EC2 t3.micro**: ~$8.50/month
- **RDS db.t3.micro**: ~$15/month
- **NAT Gateway**: ~$45/month
- **ALB**: ~$22/month
- **CloudFront**: ~$1-5/month
- **Other services**: ~$5-10/month
- **Total**: ~$98-102/month

### Cost Optimization Tips
- Use Reserved Instances for long-term deployments
- Enable CloudWatch detailed monitoring selectively
- Set up billing alerts
- Review unused resources monthly

## 🔐 Security Best Practices

### Implemented Security Features
- ✅ Secrets Manager for database credentials
- ✅ IAM roles with least privilege
- ✅ Security groups with minimal access
- ✅ SSL/TLS encryption
- ✅ Private subnets for database
- ✅ VPC isolation

### Additional Recommendations
- Enable AWS CloudTrail
- Set up AWS Config rules
- Use AWS WAF for web application firewall
- Enable GuardDuty for threat detection
- Regular security audits

## 📞 Support

### Documentation References
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
- [WordPress on AWS](https://aws.amazon.com/getting-started/hands-on/deploy-wordpress-with-amazon-rds/)

### Common Commands Reference
```bash
# Terraform basics
terraform init          # Initialize
terraform plan          # Plan changes
terraform apply         # Apply changes
terraform destroy       # Destroy resources
terraform output        # Show outputs
terraform state list    # List resources

# AWS CLI basics
aws sts get-caller-identity    # Check credentials
aws ec2 describe-instances     # List EC2 instances
aws rds describe-db-instances  # List RDS instances
aws elbv2 describe-load-balancers  # List load balancers
```

---

**Created**: September 2025  
**Version**: 1.0  
**Author**: Infrastructure Team  
**Last Updated**: September 21, 2025
