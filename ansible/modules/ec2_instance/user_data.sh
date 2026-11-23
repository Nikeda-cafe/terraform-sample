#!/bin/bash
set -e

# Update system
yum update -y

# Set hostname
hostnamectl set-hostname ${hostname}
echo "127.0.0.1 ${hostname}" >> /etc/hosts

# Install basic tools
yum install -y \
  curl \
  wget \
  git \
  vim \
  openssh-clients \
  openssh-server

# Enable and start SSH
systemctl enable sshd
systemctl start sshd

# Authorize the generated Terraform key pair for EC2 User
mkdir -p /home/ec2-user/.ssh
chmod 700 /home/ec2-user/.ssh
grep -qxF '${ssh_public_key}' /home/ec2-user/.ssh/authorized_keys 2>/dev/null || \
  echo '${ssh_public_key}' >> /home/ec2-user/.ssh/authorized_keys
chmod 600 /home/ec2-user/.ssh/authorized_keys
chown -R ec2-user:ec2-user /home/ec2-user/.ssh

# For ansible-master, install Ansible
if [[ "${hostname}" == "ansible-master" ]]; then
  yum install -y python3-pip
  pip3 install ansible
fi

echo "User data script completed for ${hostname}"
