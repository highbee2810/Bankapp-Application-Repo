variable "aws_region" {
  description = "AWS deployment region"
  type        = string
}

variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_cidr" {
  type = string
}

variable "public_subnet_cidr" {
  type = string
}

variable "private_subnet_cidr" {
  type = string
}

variable "availability_zone" {
  type = string
}

variable "allowed_ssh_cidr" {
  description = "Administrator's trusted public IP CIDR"
  type        = string
}

variable "public_key_path" {
  description = "Path to the SSH public key"
  type        = string
}

variable "bastion_instance_type" {
  type    = string
  default = "t3.micro"
}

variable "ansible_instance_type" {
  type    = string
  default = "t3.small"
}

variable "devops_servers" {
  description = "Configuration for DevOps EC2 instances"

  type = map(object({
    instance_type = string
    volume_size   = number
  }))
}