output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID"
  value       = aws_cloudfront_distribution.wordpress.id
}

output "cloudfront_domain_name" {
  description = "CloudFront distribution domain name"
  value       = aws_cloudfront_distribution.wordpress.domain_name
}

output "cloudfront_certificate_arn" {
  description = "CloudFront ACM certificate ARN"
  value       = aws_acm_certificate.cloudfront.arn
}
