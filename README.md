# terraform-test-project

Terraform practice project for learning infrastructure as code (IaC) on AWS.

## Prerequisites

- Terraform installed
- AWS account and credentials configured (for example via `aws configure`)

## Usage

```bash
terraform init
terraform plan
terraform apply
```

To tear down everything created:

```bash
terraform destroy
```

> Note: state files and `.terraform/` are git-ignored and should not be committed.

## Tech

- Terraform (HCL)
- AWS
