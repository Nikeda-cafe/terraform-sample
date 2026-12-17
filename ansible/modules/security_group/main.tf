resource "aws_security_group" "ansible" {
  name        = "${var.environment}-ansible-sg"
  description = "Security group for Ansible instances"
  vpc_id      = var.vpc_id

  tags = merge(
    var.common_tags,
    {
      Name = "${var.environment}-ansible-sg"
    }
  )
}

resource "aws_security_group_rule" "ssh_from_master" {
  type                     = "ingress"
  from_port                = 22
  to_port                  = 22
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.ansible.id
  security_group_id        = aws_security_group.ansible.id
  description              = "SSH from Ansible master"
}

resource "aws_security_group_rule" "mysql_within_group" {
  type                     = "ingress"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.ansible.id
  security_group_id        = aws_security_group.ansible.id
  description              = "MySQL from instances in this security group"
}

resource "aws_security_group_rule" "http" {
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.ansible.id
  description       = "Allow HTTP from the internet"
}

resource "aws_security_group_rule" "egress_all" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.ansible.id
  description       = "Allow all outbound traffic"
}
