data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "ansible" {
  for_each = var.instances

  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = var.security_group_ids
  iam_instance_profile   = var.iam_instance_profile
  key_name               = var.key_name

  associate_public_ip_address = true

  user_data = templatefile("${path.module}/user_data.sh", {
    hostname       = each.value.hostname
    ssh_public_key = var.ssh_public_key
  })

  tags = merge(
    var.common_tags,
    {
      Name = each.value.hostname
    }
  )

  lifecycle {
    ignore_changes = [ami]
  }
}
