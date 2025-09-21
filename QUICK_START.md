# 🚀 WordPress Infrastructure - Quick Start Guide

## ⚡ 5-Minute Setup

### Prerequisites
```bash
# Install tools
brew install terraform awscli

# Configure AWS
aws configure
```

### Deploy
```bash
# 1. Initialize
terraform init

# 2. Deploy
terraform apply -auto-approve

# 3. Get URL
terraform output website_url
```

## 📋 What You Get
- ✅ **WordPress Site** - Ready to use
- ✅ **SSL Certificate** - HTTPS enabled
- ✅ **Auto Scaling** - High availability
- ✅ **Database** - Secure RDS MySQL
- ✅ **CDN** - CloudFront distribution
- ✅ **Cost Optimized** - ~$98/month (60% savings)

## 🔧 Key URLs
```bash
# Get all URLs
terraform output

# Direct access
terraform output alb_dns_name          # Load balancer
terraform output cloudfront_domain_name # CDN
terraform output website_url           # Custom domain
```

## 🛠️ Common Tasks

### Scale Up/Down
```bash
# Scale to 2 instances
aws autoscaling update-auto-scaling-group \
  --auto-scaling-group-name wordpress-asg \
  --desired-capacity 2
```

### Get Database Password
```bash
aws secretsmanager get-secret-value \
  --secret-id wordpress-db-credentials \
  --query SecretString --output text | jq -r .password
```

### Clear CloudFront Cache
```bash
aws cloudfront create-invalidation \
  --distribution-id $(terraform output -raw cloudfront_distribution_id) \
  --paths "/*"
```

## 🗑️ Cleanup
```bash
terraform destroy -auto-approve
```

## 📞 Need Help?
See `DEPLOYMENT_MANUAL.md` for detailed instructions.
