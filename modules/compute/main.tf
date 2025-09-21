# Launch Template
resource "aws_launch_template" "wordpress" {
  name_prefix   = "${var.name_prefix}-"
  image_id      = var.ami_id
  instance_type = var.instance_type
  
  vpc_security_group_ids = [var.ec2_security_group_id]
  
  iam_instance_profile {
    name = var.instance_profile_name
  }
  
  user_data = base64encode(templatefile("${path.root}/user_data.sh", {
    db_host        = var.db_endpoint
    secret_arn     = var.secret_arn
    aws_region     = var.aws_region
  }))
  
  tag_specifications {
    resource_type = "instance"
    tags = var.common_tags
  }
}

# Auto Scaling Group
resource "aws_autoscaling_group" "wordpress" {
  name                = "${var.name_prefix}-asg"
  vpc_zone_identifier = var.private_subnet_ids
  target_group_arns   = [var.target_group_arn]
  health_check_type   = "ELB"
  
  min_size         = var.min_size
  max_size         = var.max_size
  desired_capacity = var.desired_capacity

  launch_template {
    id      = aws_launch_template.wordpress.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.name_prefix}-asg"
    propagate_at_launch = false
  }

  dynamic "tag" {
    for_each = var.common_tags
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = false
    }
  }
}
