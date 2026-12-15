output "bastion_security_group_id" {
  value = aws_security_group.bastion.id
}

output "ansible_security_group_id" {
  value = aws_security_group.ansible.id
}

output "devops_security_group_ids" {
  description = "Security group IDs for DevOps services"

  value = {
    for name, sg in aws_security_group.devops :
    name => sg.id
  }
}