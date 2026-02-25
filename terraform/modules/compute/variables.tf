variable "name_prefix" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "app_instance_type" {
  type = string
}

variable "app_instance_count" {
  type = number
}

variable "ssh_key_name" {
  type = string
}

variable "allowed_ssh_cidr" {
  type = string
}
