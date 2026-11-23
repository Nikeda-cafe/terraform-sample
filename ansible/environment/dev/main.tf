data "aws_subnets" "public" {
  filter {
    name   = "vpc-id"
    values = [var.vpc_id]
  }

  filter {
    name   = "tag:Name"
    values = ["udemy-aws-container-subnet-public*"]
  }
}

resource "tls_private_key" "ansible" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "ansible" {
  key_name   = "${var.environment}-ansible-key"
  public_key = tls_private_key.ansible.public_key_openssh
}

module "iam" {
  source = "../../modules/iam"

  environment = var.environment
  common_tags = {
    Name = "${var.environment}-ansible"
  }
}

module "security_group" {
  source = "../../modules/security_group"

  environment = var.environment
  vpc_id      = var.vpc_id
  common_tags = {
    Name = "${var.environment}-ansible"
  }
}

module "ec2_instances" {
  source = "../../modules/ec2_instance"

  instances = {
    ansible_master = {
      hostname = "ansible-master"
    }
    ansible_dev1 = {
      hostname = "ansible-dev1"
    }
    ansible_dev2 = {
      hostname = "ansible-dev2"
    }
  }

  instance_type        = "t2.micro"
  subnet_id            = data.aws_subnets.public.ids[0]
  security_group_ids   = [module.security_group.security_group_id]
  iam_instance_profile = module.iam.instance_profile_name
  key_name             = aws_key_pair.ansible.key_name
  ssh_public_key       = tls_private_key.ansible.public_key_openssh
  common_tags = {
    Name = "${var.environment}-ansible"
  }

  depends_on = [
    module.security_group,
    module.iam
  ]
}
