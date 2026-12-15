locals {
  name = "${var.project_name}-${var.environment}"
}

# Networking module
module "networking" {
  source = "./modules/networking"

  name                = local.name
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  availability_zone   = var.availability_zone
}
module "devops_servers" {
  source   = "./modules/compute"
  for_each = var.devops_servers

  name          = "${local.name}-${each.key}"
  instance_type = each.value.instance_type

  subnet_id = module.networking.private_subnet_id

  security_group_ids = [
    module.security.devops_security_group_ids[each.key]
  ]

  key_name            = module.keypair.key_name
  associate_public_ip = false
  root_volume_size    = each.value.volume_size

  depends_on = [module.networking]
}

# Security module
module "security" {
  source = "./modules/security"

  name             = local.name
  vpc_id           = module.networking.vpc_id
  allowed_ssh_cidr = var.allowed_ssh_cidr
}

# Keypair module
module "keypair" {
  source = "./modules/keypair"

  key_name        = "${local.name}-key"
  public_key_path = var.public_key_path
}

# Bastion host
module "bastion" {
  source = "./modules/compute"

  name                = "${local.name}-bastion"
  instance_type       = var.bastion_instance_type
  subnet_id           = module.networking.public_subnet_id
  security_group_ids  = [module.security.bastion_security_group_id]
  key_name            = module.keypair.key_name
  associate_public_ip = true
  root_volume_size    = 20
}

# Ansible controller
module "ansible" {
  source = "./modules/compute"

  name                = "${local.name}-ansible"
  instance_type       = var.ansible_instance_type
  subnet_id           = module.networking.private_subnet_id
  security_group_ids  = [module.security.ansible_security_group_id]
  key_name            = module.keypair.key_name
  associate_public_ip = false
  root_volume_size    = 20

  user_data = <<-EOF
    #!/bin/bash
    set -e
    export DEBIAN_FRONTEND=noninteractive
    apt-get update
    apt-get install -y ansible git python3 python3-pip
  EOF

  depends_on = [module.networking]
}