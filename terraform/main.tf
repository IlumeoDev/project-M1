data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  name_prefix = "${var.project_name}-${var.environment}"

  effective_ssh_key_name = var.ssh_public_key_path != null ? aws_key_pair.managed[0].key_name : data.aws_key_pair.existing[0].key_name

  app_inventory_hosts = [
    for idx, ip in module.compute.app_public_ips :
    "app${idx + 1} ansible_host=${ip} ansible_user=${var.ansible_ssh_user}"
  ]

  inventory_content = join("\n", concat(
    ["[app_servers]"],
    local.app_inventory_hosts,
    ["", "[db_initializer]", "app1", ""]
  ))
}

resource "aws_key_pair" "managed" {
  count = var.ssh_public_key_path != null ? 1 : 0

  key_name   = var.ssh_key_name
  public_key = file(pathexpand(var.ssh_public_key_path))
}

data "aws_key_pair" "existing" {
  count = var.ssh_public_key_path == null ? 1 : 0

  key_name = var.ssh_key_name
}

module "network" {
  source = "./modules/network"

  name_prefix          = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = slice(data.aws_availability_zones.available.names, 0, 2)
}

module "compute" {
  source = "./modules/compute"

  name_prefix        = local.name_prefix
  vpc_id             = module.network.vpc_id
  public_subnet_ids  = module.network.public_subnet_ids
  app_instance_type  = var.app_instance_type
  app_instance_count = var.app_instance_count
  ssh_key_name       = local.effective_ssh_key_name
  allowed_ssh_cidr   = var.allowed_ssh_cidr
}

module "database" {
  source = "./modules/database"

  name_prefix           = local.name_prefix
  vpc_id                = module.network.vpc_id
  private_subnet_ids    = module.network.private_subnet_ids
  app_security_group_id = module.compute.app_security_group_id
  db_engine_version     = var.db_engine_version
  db_instance_class     = var.db_instance_class
  db_name               = var.db_name
  db_username           = var.db_username
  db_password           = var.db_password
}

resource "local_file" "ansible_inventory" {
  filename        = "${path.root}/../ansible/inventory/hosts.ini"
  content         = local.inventory_content
  file_permission = "0644"
}
