output "vpc_id" {
  description = "BankApp VPC ID"
  value       = module.networking.vpc_id
}

output "public_subnet_id" {
  value = module.networking.public_subnet_id
}

output "private_subnet_id" {
  value = module.networking.private_subnet_id
}

output "bastion_public_ip" {
  description = "Public IP of the bastion host"
  value       = module.bastion.public_ip
}

output "bastion_private_ip" {
  value = module.bastion.private_ip
}

output "ansible_private_ip" {
  description = "Private IP of the Ansible controller"
  value       = module.ansible.private_ip
}

output "bastion_ssh_command" {
  value = "ssh -i ${trimsuffix(var.public_key_path, ".pub")} ubuntu@${module.bastion.public_ip}"
}

output "ansible_ssh_command" {
  value = "ssh -i ${trimsuffix(var.public_key_path, ".pub")} -J ubuntu@${module.bastion.public_ip} ubuntu@${module.ansible.private_ip}"
}


output "devops_server_private_ips" {
  description = "Private IP addresses of DevOps servers"

  value = {
    for name, server in module.devops_servers :
    name => server.private_ip
  }
}

output "devops_server_instance_ids" {
  value = {
    for name, server in module.devops_servers :
    name => server.instance_id
  }
}