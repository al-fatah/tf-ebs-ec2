variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

# REQUIRED at apply time
variable "vpc_name" {
  description = "VPC Name tag to target (e.g., ce11-tf-vpc-74)"
  type        = string
}

# OPTIONAL: pick a specific subnet in that VPC; if null, first subnet is used
variable "subnet_id" {
  description = "Existing subnet ID within the target VPC (optional)"
  type        = string
  default     = null
}

# REQUIRED at apply time — exact EC2 Name tag
variable "instance_name" {
  description = "Exact Name tag for the EC2 instance (e.g., alfatah-ebs-attach-ec2)"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Existing EC2 key pair name (optional)"
  type        = string
  default     = null
}

variable "ssh_cidr_blocks" {
  description = "CIDR blocks allowed to SSH"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
