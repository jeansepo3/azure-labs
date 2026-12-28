variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-2"
}
variable "yourname" {
  description = "Your name, lowercase, no spaces. Used to make resource names unique."
  type        = string
}

variable "ami_id" {
  description = "Windows Server 2022 Base AMI"
  type        = string
  default     = "ami-01de10b5f0b219804"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "admin_password" {
  description = "Administrator password for the Windows Server instance."
  type        = string
  sensitive   = true
}
variable "key_name" {
  description = "Key pair name"
  type        = string
  default     = "key_lab6_jevie"
}

variable "iam_instance_profile" {
  description = "IAM instance profile"
  type        = string
  default     = "profile-azure-migrate-jevie"
}

