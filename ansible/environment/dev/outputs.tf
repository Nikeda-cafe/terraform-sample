output "ansible_instances" {
  description = "Ansible EC2 instances information"
  value       = module.ec2_instances.instances
}

output "security_group_id" {
  description = "Security group ID for Ansible instances"
  value       = module.security_group.security_group_id
}

output "iam_role_name" {
  description = "IAM role name for EC2 instances"
  value       = module.iam.role_name
}

output "ansible_private_key" {
  description = "Private key for SSH access from the Ansible master"
  value       = tls_private_key.ansible.private_key_pem
  sensitive   = true
}
