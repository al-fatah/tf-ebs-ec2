# -------------------------------------------------------------------
# Data sources: target VPC by Name, choose a subnet, get its AZ
# -------------------------------------------------------------------

data "aws_vpc" "target" {
  filter {
    name   = "tag:Name"
    values = [var.vpc_name]
  }
}

data "aws_subnets" "in_vpc" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.target.id]
  }
}

locals {
  selected_subnet_id = coalesce(var.subnet_id, tolist(data.aws_subnets.in_vpc.ids)[0])
}

data "aws_subnet" "selected" {
  id = local.selected_subnet_id
}

locals {
  chosen_az = data.aws_subnet.selected.availability_zone
}

# -------------------------------------------------------------------
# AMI
# -------------------------------------------------------------------
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["137112412989"] # Amazon

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# -------------------------------------------------------------------
# Resources
# -------------------------------------------------------------------

resource "aws_security_group" "ssh" {
  name        = "${var.instance_name}-ssh-sg"
  description = "Allow SSH"
  vpc_id      = data.aws_vpc.target.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.ssh_cidr_blocks
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.instance_name}-ssh-sg"
  }
}

resource "aws_instance" "ec2" {
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.instance_type
  subnet_id                   = data.aws_subnet.selected.id
  vpc_security_group_ids      = [aws_security_group.ssh.id]
  associate_public_ip_address = true
  key_name                    = var.key_name

  tags = {
    Name = var.instance_name
  }
}

resource "aws_ebs_volume" "data" {
  availability_zone = local.chosen_az
  size              = 1
  type              = "gp3"
  iops              = 3000
  throughput        = 125

  tags = {
    Name = "${var.instance_name}-data-ebs"
  }
}

resource "aws_volume_attachment" "attach" {
  device_name = "/dev/sdf"   # appears as /dev/xvdf on AL2023
  volume_id   = aws_ebs_volume.data.id
  instance_id = aws_instance.ec2.id
}