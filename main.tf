terraform {
  required_version = ">= 1.7.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Security group: SSH only from your own IP, HTTP from anywhere.
resource "aws_security_group" "web" {
  name        = "${var.project_name}-web-sg"
  description = "SSH from admin IP, HTTP from anywhere"

  ingress {
    description = "SSH from admin"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.project_name}-web-sg"
    Project = var.project_name
  }
}

resource "aws_instance" "web" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.web.id]
  monitoring             = true

  # Require IMDSv2 session tokens - blocks the classic SSRF-to-credentials path.
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
  }

  user_data = <<-EOT
    #!/bin/bash
    yum install -y httpd || apt-get install -y apache2
    systemctl enable httpd || systemctl enable apache2
    systemctl start httpd || systemctl start apache2
    echo "<h1>Hello from ${var.project_name}</h1>" > /var/www/html/index.html
  EOT

  tags = {
    Name    = "${var.project_name}-web"
    Project = var.project_name
  }
}
