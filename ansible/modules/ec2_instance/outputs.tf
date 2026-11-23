output "instances" {
  description = "EC2 instance details"
  value = {
    for name, instance in aws_instance.ansible : name => {
      id                = instance.id
      instance_id       = instance.id
      private_ip        = instance.private_ip
      public_ip         = instance.public_ip
      availability_zone = instance.availability_zone
    }
  }
}
