variable "aws_region" {
  description = "AWS region for GreenGrid resources."
  type        = string
  default     = "ap-south-1"
}

variable "aws_profile" {
  description = "Local AWS CLI profile used by the operator."
  type        = string
  default     = "participant17"
}

variable "project" {
  description = "Short project identifier used in resource names."
  type        = string
  default     = "greengrid"
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR for the dedicated GreenGrid VPC."
  type        = string
  default     = "10.60.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR for the public application subnet."
  type        = string
  default     = "10.60.1.0/24"
}

variable "availability_zone" {
  description = "Availability Zone for the public subnet."
  type        = string
  default     = "ap-south-1a"
}

variable "instance_type" {
  description = "EC2 instance type; confirm lab availability and quota before apply."
  type        = string
  default     = "t3.micro"
}

variable "ssh_allowed_cidr" {
  description = "Operator public IPv4 address in CIDR notation, normally /32."
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0))
    error_message = "ssh_allowed_cidr must be a valid IPv4 or IPv6 CIDR."
  }
}

variable "ssh_public_key_path" {
  description = "Path to the operator's SSH public key on the private VM."
  type        = string
  default     = "~/.ssh/greengrid_aws.pub"
}
