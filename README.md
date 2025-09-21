# 🚀 WordPress Infrastructure on AWS

A cost-optimized, secure, and scalable WordPress deployment on AWS using Terraform with modular architecture.

## ✨ Features

- 🏗️ **Modular Architecture** - 6 specialized Terraform modules
- 💰 **Cost Optimized** - 60% cost reduction (~$98/month)
- 🔒 **Security First** - Secrets Manager, IAM roles, SSL/TLS
- 📈 **Auto Scaling** - High availability with load balancing
- 🌐 **CDN Ready** - CloudFront with custom domain support
- 🔧 **Production Ready** - Best practices and monitoring

## 🏗️ Architecture

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   CloudFront    │────│  Application     │────│   Auto Scaling  │
│      (CDN)      │    │  Load Balancer   │    │      Group      │
└─────────────────┘    └──────────────────┘    └─────────────────┘
                                │                        │
                                │                        │
                       ┌────────▼────────┐    ┌─────────▼─────────┐
                       │   Public        │    │   Private         │
                       │   Subnets       │    │   Subnets         │
                       └─────────────────┘    └───────────────────┘
                                                       │
                                              ┌────────▼────────┐
                                              │   Database      │
                                              │   Subnets       │
                                              │   (RDS MySQL)   │
                                              └─────────────────┘
```

## 💰 Cost Breakdown

| Service | Monthly Cost | Optimization |
|---------|-------------|--------------|
| EC2 t3.micro | $8.50 | Free tier eligible |
| RDS db.t3.micro | $15.00 | Single-AZ deployment |
| NAT Gateway | $45.00 | Single gateway |
| ALB | $22.00 | Standard pricing |
| CloudFront | $1-5 | Pay per use |
| **Total** | **~$98-102** | **60% savings** |

## 🚀 Quick Start

### Prerequisites
```bash
# Install required tools
brew install terraform awscli

# Configure AWS credentials
aws configure
```

### Deploy
```bash
# Clone and navigate
git clone <repository>
cd wordpress-infrastructure

# Initialize and deploy
terraform init
terraform apply

# Get your WordPress URL
terraform output website_url
```

## 📁 Project Structure

```
├── main.tf                    # Root module configuration
├── variables.tf               # Input variables
├── outputs.tf                 # Output values
├── terraform.tfvars          # Variable values
├── provider.tf               # AWS provider setup
├── versions.tf               # Version constraints
├── modules/
│   ├── networking/            # VPC, subnets, NAT
│   ├── security/              # Security groups, IAM
│   ├── database/              # RDS, Secrets Manager
│   ├── compute/               # EC2, Auto Scaling
│   ├── loadbalancer/          # ALB, target groups
│   └── cdn/                   # CloudFront, certificates
├── DEPLOYMENT_MANUAL.md       # Detailed deployment guide
├── QUICK_START.md            # 5-minute setup guide
└── MODULES.md                # Module documentation
```

## 🔧 Configuration

### Basic Configuration
Edit `terraform.tfvars`:
```hcl
# Network Configuration
vpc_cidr = "10.0.0.0/16"
availability_zones = ["ap-southeast-1a", "ap-southeast-1b"]

# Instance Configuration
instance_type = "t3.micro"
min_size = 1
max_size = 2
desired_capacity = 1
```

### Custom Domain (Optional)
```hcl
# Add your domain
domain_name = "your-domain.com"
```

## 🛠️ Management Commands

### Infrastructure Management
```bash
# Plan changes
terraform plan

# Apply changes
terraform apply

# Destroy infrastructure
terraform destroy
```

### WordPress Management
```bash
# Scale instances
aws autoscaling update-auto-scaling-group \
  --auto-scaling-group-name wordpress-asg \
  --desired-capacity 2

# Get database password
aws secretsmanager get-secret-value \
  --secret-id wordpress-db-credentials \
  --query SecretString --output text | jq -r .password

# Clear CDN cache
aws cloudfront create-invalidation \
  --distribution-id $(terraform output -raw cloudfront_distribution_id) \
  --paths "/*"
```

## 🔒 Security Features

- ✅ **Secrets Manager** - Secure database credential storage
- ✅ **IAM Roles** - Least privilege access
- ✅ **Security Groups** - Network-level security
- ✅ **SSL/TLS** - End-to-end encryption
- ✅ **Private Subnets** - Database isolation
- ✅ **VPC** - Network isolation

## 📊 Monitoring

### Health Checks
```bash
# Check target group health
aws elbv2 describe-target-health \
  --target-group-arn $(terraform output -raw target_group_arn)

# Check RDS status
aws rds describe-db-instances \
  --db-instance-identifier wordpress-db
```

### Logs
- **Application Logs**: CloudWatch Logs
- **Access Logs**: ALB access logs
- **System Logs**: Systems Manager Session Manager

## 🔄 Environments

### Multiple Environments
```bash
# Create workspaces
terraform workspace new staging
terraform workspace new production

# Switch environments
terraform workspace select staging
```

### Environment-Specific Variables
```hcl
# staging.tfvars
instance_type = "t3.micro"
min_size = 1

# production.tfvars
instance_type = "t3.small"
min_size = 2
```

## 🧪 Testing

### Validation
```bash
# Validate configuration
terraform validate

# Format code
terraform fmt -recursive

# Security scan
tfsec .
```

### Module Testing
```bash
# Test individual modules
terraform plan -target=module.networking
terraform plan -target=module.database
```

## 📚 Documentation

- 📖 [Deployment Manual](DEPLOYMENT_MANUAL.md) - Complete setup guide
- ⚡ [Quick Start](QUICK_START.md) - 5-minute deployment
- 🧩 [Modules](MODULES.md) - Module documentation
- 🔧 [Troubleshooting](TROUBLESHOOTING.md) - Common issues

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

### Development Guidelines
- Follow Terraform best practices
- Update documentation
- Test changes thoroughly
- Use conventional commit messages

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

### Getting Help
- 📖 Check the documentation files
- 🐛 Report issues via GitHub Issues
- 💬 Join our community discussions

### Common Issues
- Certificate validation timeouts
- Database connection issues
- Auto Scaling problems
- CloudFront cache issues

See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for solutions.

## 🎯 Roadmap

### Upcoming Features
- [ ] Multi-region deployment
- [ ] Blue-green deployment support
- [ ] Enhanced monitoring dashboard
- [ ] Automated backup solution
- [ ] WAF integration
- [ ] Container-based deployment option

### Version History
- **v1.0.0** - Initial modular release
- **v0.9.0** - Cost optimization features
- **v0.8.0** - Security enhancements
- **v0.7.0** - Basic WordPress deployment

---

**Built with ❤️ using Terraform and AWS**

[![Terraform](https://img.shields.io/badge/Terraform-v1.0+-623CE4?logo=terraform)](https://terraform.io)
[![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?logo=amazon-aws)](https://aws.amazon.com)
[![WordPress](https://img.shields.io/badge/WordPress-CMS-21759B?logo=wordpress)](https://wordpress.org)
