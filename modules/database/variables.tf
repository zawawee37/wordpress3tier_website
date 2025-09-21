variable "name_prefix" {
  description = "Name prefix for resources"
  type        = string
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
}

variable "db_username" {
  description = "Database username"
  type        = string
  default     = "wordpress"
}

variable "database_subnet_ids" {
  description = "Database subnet IDs"
  type        = list(string)
}

variable "rds_security_group_id" {
  description = "RDS security group ID"
  type        = string
}

variable "availability_zone" {
  description = "Availability zone for single-AZ RDS"
  type        = string
}

variable "common_tags" {
  description = "Common tags for resources"
  type        = map(string)
}
