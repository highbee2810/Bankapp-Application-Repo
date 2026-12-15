
  locals {
  service_rules = {
    jenkins_ui = {
      target = "jenkins"
      source = "bastion"
      port   = 8080
    }

    sonar_ui = {
      target = "sonarqube"
      source = "bastion"
      port   = 9000
    }

    nexus_ui = {
      target = "nexus"
      source = "bastion"
      port   = 8081
    }

    jenkins_to_sonar = {
      target = "sonarqube"
      source = "jenkins"
      port   = 9000
    }

    sonar_to_jenkins = {
      target = "jenkins"
      source = "sonarqube"
      port   = 8080
    }

    jenkins_to_nexus = {
      target = "nexus"
      source = "jenkins"
      port   = 8081
    }

    jenkins_to_registry = {
      target = "nexus"
      source = "jenkins"
      port   = 8085
    }

    docker_to_registry = {
      target = "nexus"
      source = "docker"
      port   = 8085
    }

    bankapp_test = {
      target = "docker"
      source = "bastion"
      port   = 8080
    }

    jenkins_to_docker = {
      target = "docker"
      source = "jenkins"
      port   = 8080
    }
  }
}

resource "aws_vpc_security_group_ingress_rule" "services" {
  for_each = local.service_rules

  security_group_id = aws_security_group.devops[
    each.value.target
  ].id

  referenced_security_group_id = (
    each.value.source == "bastion"
    ? aws_security_group.bastion.id
    : aws_security_group.devops[each.value.source].id
  )

  from_port   = each.value.port
  to_port     = each.value.port
  ip_protocol = "tcp"
}

# Allow Jenkins to execute deployment commands
# on the Ansible controller
resource "aws_vpc_security_group_ingress_rule" "jenkins_to_ansible" {
  security_group_id            = aws_security_group.ansible.id
  referenced_security_group_id = aws_security_group.devops["jenkins"].id

  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
}
locals {
  devops_services = toset([
    "jenkins",
    "sonarqube",
    "nexus",
    "docker"
  ])
}

resource "aws_security_group" "devops" {
  for_each = local.devops_services

  name        = "${var.name}-${each.key}-sg"
  description = "Security group for ${each.key}"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.name}-${each.key}-sg"
  }
}

# Allow SSH from the bastion
resource "aws_vpc_security_group_ingress_rule" "devops_bastion_ssh" {
  for_each = aws_security_group.devops

  security_group_id            = each.value.id
  referenced_security_group_id = aws_security_group.bastion.id

  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
}

# Allow Ansible to manage all DevOps servers
resource "aws_vpc_security_group_ingress_rule" "devops_ansible_ssh" {
  for_each = aws_security_group.devops

  security_group_id            = each.value.id
  referenced_security_group_id = aws_security_group.ansible.id

  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
}

# Allow outbound connectivity
resource "aws_vpc_security_group_egress_rule" "devops" {
  for_each = aws_security_group.devops

  security_group_id = each.value.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
# Bastion security group
resource "aws_security_group" "bastion" {
  name        = "${var.name}-bastion-sg"
  description = "Security group for bastion host"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.name}-bastion-sg"
  }
}

# Ansible security group
resource "aws_security_group" "ansible" {
  name        = "${var.name}-ansible-sg"
  description = "Security group for Ansible controller"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.name}-ansible-sg"
  }
}

# Allow administrator to access bastion
resource "aws_vpc_security_group_ingress_rule" "bastion_ssh" {
  security_group_id = aws_security_group.bastion.id
  cidr_ipv4         = var.allowed_ssh_cidr
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

# Allow SSH from bastion to Ansible
resource "aws_vpc_security_group_ingress_rule" "ansible_ssh" {
  security_group_id            = aws_security_group.ansible.id
  referenced_security_group_id = aws_security_group.bastion.id
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"
}

# Bastion outbound traffic
resource "aws_vpc_security_group_egress_rule" "bastion" {
  security_group_id = aws_security_group.bastion.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# Ansible outbound traffic
resource "aws_vpc_security_group_egress_rule" "ansible" {
  security_group_id = aws_security_group.ansible.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}