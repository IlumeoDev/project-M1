variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-3"
}

variable "project_name" {
  description = "Project prefix for resource naming"
  type        = string
  default     = "ansible-tf-demo"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "lab"
}

variable "vpc_cidr" {
  description = "CIDR of the VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs for app servers"
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDRs for DB"
  type        = list(string)
  default     = ["10.20.11.0/24", "10.20.12.0/24"]
}

variable "app_instance_type" {
  description = "EC2 type for application servers"
  type        = string
  default     = "t3.micro"
}

variable "app_instance_count" {
  description = "Number of application servers"
  type        = number
  default     = 2

  validation {
    condition     = var.app_instance_count >= 2
    error_message = "At least two app servers are required."
  }
}

variable "ssh_key_name" {
  description = "Existing EC2 key pair name used by Ansible"
  type        = string

  validation {
    condition     = !endswith(var.ssh_key_name, ".pub")
    error_message = "ssh_key_name must be the AWS Key Pair name (example: msaillardpop), not a local .pub filename."
  }
}

variable "ssh_public_key_path" {
  description = "Local path to .pub key file. If set, Terraform creates the AWS key pair with ssh_key_name."
  type        = string
  nullable    = true
  default     = null

  validation {
    condition     = var.ssh_public_key_path == null || endswith(var.ssh_public_key_path, ".pub")
    error_message = "ssh_public_key_path must point to a .pub file."
  }
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to SSH to app servers"
  type        = string
}

variable "ansible_ssh_user" {
  description = "SSH user written in generated Ansible inventory"
  type        = string
  default     = "ubuntu"
}

variable "db_engine_version" {
  description = "PostgreSQL engine version. Set null to let AWS choose a compatible version for the region."
  type        = string
  nullable    = true
  default     = null
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t4g.micro"
}

variable "db_name" {
  description = "Application database name"
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "Master DB username"
  type        = string
  default     = "appadmin"
}

variable "db_password" {
  description = "Master DB password"
  type        = string
  sensitive   = true
}

variable "access_key" {
  description = "AWS access key ID"
  type        = string
  nullable    = true
  default     = null
  sensitive   = true
}

variable "secret_key" {
  description = "AWS secret access key"
  type        = string
  nullable    = true
  default     = null
  sensitive   = true
}
