# Native Terraform tests. The AWS provider is mocked, so these run in CI
# with no AWS account, no credentials and no real infrastructure.
# Run locally with: terraform init -backend=false && terraform test

mock_provider "aws" {}

variables {
  aws_region    = "us-east-1"
  project_name  = "terraform-test"
  instance_type = "t3.micro"
  ami_id        = "ami-0123456789abcdef0"
  key_name      = "test-key"
  admin_cidr    = "203.0.113.10/32"
}

run "ssh_is_only_open_to_the_admin_ip" {
  command = plan

  assert {
    condition = anytrue([
      for rule in aws_security_group.web.ingress :
      rule.from_port == 22 && length([for cidr in rule.cidr_blocks : cidr if cidr == "203.0.113.10/32"]) > 0
    ])
    error_message = "SSH (port 22) must be allowed from the admin /32 address."
  }

  assert {
    condition = !anytrue([
      for rule in aws_security_group.web.ingress :
      rule.from_port == 22 && length([for cidr in rule.cidr_blocks : cidr if cidr == "0.0.0.0/0"]) > 0
    ])
    error_message = "SSH (port 22) must never be open to 0.0.0.0/0."
  }

  assert {
    condition = anytrue([
      for rule in aws_security_group.web.ingress :
      rule.from_port == 80 && length([for cidr in rule.cidr_blocks : cidr if cidr == "0.0.0.0/0"]) > 0
    ])
    error_message = "HTTP (port 80) should stay open so the web server is reachable."
  }
}

run "instance_is_hardened" {
  command = plan

  assert {
    condition     = aws_instance.web.instance_type == "t3.micro"
    error_message = "Instance type should come from the instance_type variable."
  }

  assert {
    condition     = aws_instance.web.metadata_options[0].http_tokens == "required"
    error_message = "IMDSv2 tokens must be required (http_tokens = required)."
  }

  assert {
    condition     = aws_instance.web.root_block_device[0].encrypted == true
    error_message = "The root EBS volume must be encrypted."
  }

  assert {
    condition     = aws_instance.web.monitoring == true
    error_message = "Detailed monitoring should be enabled."
  }

  assert {
    condition     = aws_instance.web.tags["Project"] == "terraform-test"
    error_message = "The instance must carry the Project tag for cost tracking."
  }
}

run "rejects_ssh_open_to_the_world" {
  command = plan

  variables {
    admin_cidr = "0.0.0.0/0"
  }

  expect_failures = [
    var.admin_cidr,
  ]
}

run "rejects_placeholder_ami" {
  command = plan

  variables {
    ami_id = "ami-xxxxxxxxxxxxxxxxx"
  }

  expect_failures = [
    var.ami_id,
  ]
}

run "rejects_oversized_instance_type" {
  command = plan

  variables {
    instance_type = "m5.24xlarge"
  }

  expect_failures = [
    var.instance_type,
  ]
}
