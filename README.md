# Tech Fest 2026 — Automated AWS Infrastructure (IaC)

**Course:** Cloud Computing Lab (BSE-V) — Fatima Jinnah Women University, Rawalpindi  
**Lab:** Lab 15: Open Ended Lab (Automated Website Deployment on AWS)  

## Overview
This repository automates the deployment of a highly available **Tech Fest 2026** website on AWS using **Terraform** (Infrastructure as Code) and **Ansible** (Configuration Management).

## Architecture
- **Region:** `ap-south-1` (Mumbai)
- **Networking:** Custom VPC (`10.0.0.0/16`) with 2 public subnets in different Availability Zones, an Internet Gateway, and a public Route Table.
- **Compute:** 2× Ubuntu `t3.micro` EC2 instances (`web1` and `web2`) behind an **AWS Application Load Balancer (ALB)**.
- **Configuration:** Ansible installs Nginx and deploys a custom HTML page displaying each server's hostname and IP.
- **Remote State:** Terraform state is stored remotely in an encrypted, versioned Amazon S3 bucket (`techfest-tfstate-412353229243-ap-south-1`).

## Open-Ended Design Decisions

1. **Network Design (VPC CIDR & Subnets):**
   - **VPC CIDR:** `10.0.0.0/16` provides ample room for future expansion (e.g., private subnets for databases or monitoring).
   - **Subnets:** 2 public subnets across 2 different Availability Zones (`ap-south-1a` and `ap-south-1b`) for high availability and AWS ALB requirements.

2. **Web Server & File Deployment:**
   - **Web Server:** **Nginx** was chosen over Apache because it is lightweight, fast, and consumes less memory on free-tier `t3.micro` instances.
   - **Deployment:** Files are deployed automatically using Ansible's `copy` module directly into `/var/www/html/index.html` with Jinja2 variables (`{{ inventory_hostname }}` and `{{ ansible_host }}`) so each server uniquely identifies itself behind the load balancer.

3. **Security & Cost Optimization:**
   - **Secrets & Keys:** SSH private keys (`.pem`), `.terraform/`, and `.tfstate` files are excluded via `.gitignore` so sensitive data is never pushed to GitHub.
   - **Firewall Rules:** SSH (port 22) is restricted strictly to the administrator's public IP (`/32`), while HTTP (port 80) is served publicly through the ALB.
   - **Remote State:** Stored in an encrypted, versioned S3 bucket instead of locally on a laptop.
   - **Cost Control:** Uses free-tier eligible `t3.micro` instances, resource tags (`Name`), and full teardown via `terraform destroy` after the event to eliminate idle charges.

4. **Extra Feature:**
   - Added Terraform **input variable validation** (`server_count >= 2`) to enforce high availability behind the load balancer, and **S3 bucket versioning + encryption** for safe state recovery.

## How to Run
```bash
# 1. Provision AWS infrastructure
cd terraform
terraform init
terraform apply

# 2. Configure web servers with Ansible
cd ../ansible
ansible webservers -i inventory.ini -m ping
ansible-playbook -i inventory.ini playbook.yml

# 3. Clean up all resources after the event
cd ../terraform
terraform destroy
```
