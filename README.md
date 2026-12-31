# terraform-test-project

[![Terraform](https://github.com/ShehrozSamar/terraform-test-project/actions/workflows/terraform.yml/badge.svg)](https://github.com/ShehrozSamar/terraform-test-project/actions/workflows/terraform.yml)

A small, real Terraform project: it provisions an AWS EC2 instance running a web server, with a security group that allows HTTP from anywhere and SSH only from your own IP.

The instance is hardened by default: IMDSv2 tokens are required, the root EBS volume is encrypted (gp3), and detailed monitoring is on. Input variables are validated, so mistakes like opening SSH to `0.0.0.0/0`, leaving the placeholder AMI ID in place, or picking an oversized instance type fail fast at plan time instead of in AWS.

## Files

- `main.tf` - AWS provider, security group and EC2 instance (installs Apache via user_data)
- `variables.tf` - region, instance type, AMI, key pair and admin IP variables, each with validation rules
- `outputs.tf` - instance ID, public IP and website URL
- `terraform.tfvars.example` - copy to `terraform.tfvars` and fill in your values
- `tests/main.tftest.hcl` - native Terraform tests using a mocked AWS provider

## Prerequisites

- Terraform >= 1.7 installed
- AWS account and credentials configured (for example via `aws configure`)
- An existing EC2 key pair in your chosen region

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars with your AMI ID, key pair name and public IP
terraform init
terraform plan
terraform apply
```

After apply, open the `website_url` output in a browser.

To tear down everything created:

```bash
terraform destroy
```

> Note: `terraform.tfvars`, state files and `.terraform/` are gitignored and must not be committed.

## Testing

The tests mock the AWS provider, so they need no AWS account or credentials and create nothing:

```bash
terraform init -backend=false
terraform test
```

They check that SSH is only open to the admin `/32` (never `0.0.0.0/0`), HTTP stays reachable, IMDSv2 is required, the root volume is encrypted, and that invalid inputs (world-open SSH, placeholder AMI, oversized instance type) are rejected by variable validation.

CI (GitHub Actions) runs `terraform fmt -check`, `terraform validate` and `terraform test` on every push and pull request, with the Terraform version pinned for reproducibility.

## Tech

- Terraform (HCL) with native tests and a mocked provider
- AWS EC2 + Security Groups
- GitHub Actions CI
