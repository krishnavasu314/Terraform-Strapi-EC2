# TASK-3: Run Strapi on EC2 using Terraform

## Overview
This project provisions AWS networking and an EC2 instance using Terraform modules. The EC2 instance installs Node.js and Strapi via `user_data`, then starts Strapi on port 1337. The Strapi Admin UI is reachable at the EC2 public IP.

## Tech Stack
- AWS EC2 (Ubuntu 22.04)
- Terraform (module structure)
- Node.js 20 + yarn
- Strapi

## Prerequisites
- AWS CLI configured (`aws configure`)
- Terraform installed
- SSH available in PowerShell
- IAM permissions for VPC, Subnet, IGW, Route Table, SG, EC2, Key Pair

## Project Structure
```txt
task-3-terraform-strapi/
terraform/
  main.tf
  variables.tf
  outputs.tf
  versions.tf
  .secrets/
  modules/
    network/
      main.tf
      variables.tf
      outputs.tf
    ec2-strapi/
      main.tf
      variables.tf
      outputs.tf
```

## How It Works
- Networking is created in the `network` module.
- The `ec2-strapi` module generates a local `.pem` key, creates the EC2 instance, installs Node.js, creates a Strapi app, and starts Strapi on `0.0.0.0:1337`.
- Strapi logs are written to `/home/ubuntu/strapi.log`.

## Usage

1. Initialize and apply
```bash
cd terraform
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

2. Check outputs
```bash
terraform output
```

Expected outputs:
- `ec2_public_ip`
- `ssh_command`
- `strapi_url`

Example:
```
ec2_public_ip = "3.111.245.92"
ssh_command   = "ssh -i terraform/.secrets/task-3-strapi.pem ubuntu@3.111.245.92"
strapi_url    = "http://3.111.245.92:1337/admin"
```

3. Verify Strapi
Open in a browser:
```
http://<EC2_PUBLIC_IP>:1337/admin
```

## Data Notes
The default Strapi quickstart uses SQLite stored on the EC2 disk:
```
/home/ubuntu/strapi-app/.tmp/data.db
```
If the instance is terminated, data is lost unless you move to an external DB (RDS) or take backups.

## Cleanup
```bash
terraform destroy
```
