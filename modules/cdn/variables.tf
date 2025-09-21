variable "name_prefix" {
  description = "Name prefix for resources"
  type        = string
}

variable "domain_name" {
  description = "Domain name for CloudFront alias"
  type        = string
}

variable "alb_dns_name" {
  description = "ALB DNS name for CloudFront origin"
  type        = string
}

variable "common_tags" {
  description = "Common tags for resources"
  type        = map(string)
}
