output "launch_template_id" {
  description = "Launch template ID"
  value       = aws_launch_template.wordpress.id
}

output "autoscaling_group_name" {
  description = "Auto Scaling Group name"
  value       = aws_autoscaling_group.wordpress.name
}

output "autoscaling_group_arn" {
  description = "Auto Scaling Group ARN"
  value       = aws_autoscaling_group.wordpress.arn
}
