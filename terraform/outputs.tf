output "app_public_ips" {
  description = "Public IP addresses of app servers"
  value       = module.compute.app_public_ips
}

output "app_private_ips" {
  description = "Private IP addresses of app servers"
  value       = module.compute.app_private_ips
}

output "db_endpoint" {
  description = "RDS endpoint"
  value       = module.database.db_endpoint
}

output "db_port" {
  description = "RDS port"
  value       = module.database.db_port
}

output "db_name" {
  description = "Database name"
  value       = var.db_name
}

output "db_username" {
  description = "Database username"
  value       = var.db_username
}
