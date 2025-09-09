output "instance_id" {
  value = aws_instance.ec2.id
}

output "instance_name" {
  value = var.instance_name
}

output "instance_public_ip" {
  value = aws_instance.ec2.public_ip
}

output "volume_id" {
  value = aws_ebs_volume.data.id
}

output "availability_zone" {
  value = local.chosen_az
}

output "vpc_id" {
  value = data.aws_vpc.target.id
}