# terraform-test-project

A small, real Terraform project: it provisions an AWS EC2 instance running a web server, with a security group that allows HTTP from anywhere and SSH only from your own IP.

## Files

- `main.tf` - AWS provider, security group and EC2 instance (installs Apache via user_data)
- `variables.tf` - region, instance type, AMI, key pair and admin IP variables
- `outputs.tf` - instance ID, public IP and website URL
- `terraform.tfvars.example` - copy to `terraform.tfvars` and fill in your values

## Prerequisites

- Terraform >= 1.5 installed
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

## Tech

- Terraform (HCL)
- AWS EC2 + Security Groups
