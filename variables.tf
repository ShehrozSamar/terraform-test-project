variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]$", var.aws_region))
    error_message = "aws_region must look like a real AWS region, e.g. us-east-1 or me-central-1."
  }
}

variable "project_name" {
  description = "Name used for tagging and naming resources"
  type        = string
  default     = "terraform-test"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,29}$", var.project_name))
    error_message = "project_name must be 3-30 characters of lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t2.micro", "t3.micro", "t3.small", "t3.medium"], var.instance_type)
    error_message = "instance_type must be one of t2.micro, t3.micro, t3.small, t3.medium (small, cheap types for this practice project)."
  }
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance (Amazon Linux 2023 for your region)"
  type        = string

  validation {
    condition     = can(regex("^ami-[0-9a-f]{8,17}$", var.ami_id))
    error_message = "ami_id must be a real AMI ID like ami-0123456789abcdef0, not the placeholder from the example file."
  }
}

variable "key_name" {
  description = "Name of an existing EC2 key pair for SSH access"
  type        = string

  validation {
    condition     = length(trimspace(var.key_name)) > 0
    error_message = "key_name must not be empty - name an existing EC2 key pair in your region."
  }
}

variable "admin_cidr" {
  description = "Your public IP in CIDR form, e.g. 203.0.113.10/32 - SSH is only allowed from here"
  type        = string

  validation {
    condition     = can(cidrhost(var.admin_cidr, 0)) && endswith(var.admin_cidr, "/32")
    error_message = "admin_cidr must be a single IPv4 address with /32, e.g. 203.0.113.10/32. Never use 0.0.0.0/0 - that would open SSH to the whole internet."
  }
}
