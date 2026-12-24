# AWS Deployment Runbook

This runbook is executed from the private online VM. GitHub Actions validates code and builds the application image; it does not hold AWS credentials or deploy infrastructure.

## 1. Preconditions

- AWS migration PR merged into `main`.
- AWS CLI profile `participant17` authenticated to the assigned lab account.
- Account identity and region verified.
- EC2 instance type, VPC/subnet CIDRs, availability zone, IAM permissions and S3 naming availability checked.
- Current operator public IP confirmed.
- Terraform plan reviewed, cost/quota checks completed and approval obtained before apply.
- SSH private key remains on the private operator VM.

## 2. AWS authentication and identity

Authenticate using the lab's approved remote login flow:

```bash
aws login --profile participant17 --region ap-south-1 --remote
aws sts get-caller-identity --profile participant17
aws configure get region --profile participant17
```

Confirm the returned account is the assigned training account. Do not paste browser authorization codes, passwords or access keys into chat or commit them to Git.

## 3. Create an SSH key and configure Terraform

```bash
mkdir -p ~/.ssh && chmod 700 ~/.ssh
ssh-keygen -t ed25519 -f ~/.ssh/greengrid_aws -C "greengrid-aws-capstone"
chmod 600 ~/.ssh/greengrid_aws
curl -4 https://api.ipify.org
```

Copy the example variables and edit them locally:

```bash
cd terraform-aws
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars
```

Set the operator's public IP with `/32`. Confirm the public key path, availability zone and instance type. Never commit `terraform.tfvars`.

```bash
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan -out=aws-tfplan
terraform show aws-tfplan
```

Review all proposed resources and permissions, especially IAM role/profile creation, EC2, public IPv4, EBS and S3. Apply only after explicit approval:

```bash
terraform apply aws-tfplan
terraform output
```

Do not commit Terraform state or plan files.

## 4. Configure EC2 with Ansible

Return to the repository root. Install Ansible on the private operator VM if required:

```bash
sudo apt-get update
sudo apt-get install -y ansible
cp ansible/inventory/hosts.yml.example ansible/inventory/hosts.yml
```

Set the inventory host IP to the Terraform output. Verify SSH connectivity and host identity:

```bash
EC2_IP="$(cd terraform-aws && terraform output -raw ec2_public_ip)"
ssh -i ~/.ssh/greengrid_aws ubuntu@"$EC2_IP"
```

After verifying the host fingerprint and confirming login, exit the SSH session and run:

```bash
ansible-playbook -i ansible/inventory/hosts.yml ansible/playbook.yml --syntax-check
ansible-playbook -i ansible/inventory/hosts.yml ansible/playbook.yml --check --diff
ansible-playbook -i ansible/inventory/hosts.yml ansible/playbook.yml
```

The playbook installs Docker Engine, the Compose plugin and Nginx. It configures Nginx to proxy HTTP traffic to the loopback-only Flask service on port 8000. HTTPS/TLS is not configured by this playbook.

## 5. Transfer application files and configure secrets

From the repository root on the private operator VM:

```bash
EC2_IP="$(cd terraform-aws && terraform output -raw ec2_public_ip)"
rsync -az \
  --exclude='.git/' \
  --exclude='.env' \
  --exclude='ansible/inventory/hosts.yml' \
  --exclude='terraform/terraform.tfvars' \
  --exclude='terraform-aws/terraform.tfvars' \
  --exclude='terraform-aws/.terraform/' \
  --exclude='terraform-aws/*.tfstate*' \
  --exclude='terraform-aws/*.tfplan' \
  ./ ubuntu@"$EC2_IP":/home/ubuntu/greengrid/
```

Create the Grafana secret locally and copy only the environment file to EC2:

```bash
cp .env.example .env
openssl rand -base64 32
nano .env
chmod 600 .env
scp -i ~/.ssh/greengrid_aws .env ubuntu@"$EC2_IP":/home/ubuntu/greengrid/.env
```

Set the generated value as `GRAFANA_ADMIN_PASSWORD`. Do not commit or paste the secret into chat.

## 6. Start Docker Compose on EC2

```bash
ssh -i ~/.ssh/greengrid_aws ubuntu@"$EC2_IP"
cd ~/greengrid
chmod 600 .env
sudo docker compose config --quiet
./scripts/deploy-compose.sh
sudo docker compose ps
sudo docker compose logs --tail=100
```

## 7. Verify the service and monitoring

```bash
./scripts/health-check.sh
curl -fsS http://127.0.0.1:8000/api/facilities
curl -fsS http://127.0.0.1:8000/metrics | grep greengrid_generation_kw
curl -fsS http://127.0.0.1:9090/-/ready
```

Access Grafana through an SSH tunnel from the private operator VM:

```bash
ssh -i ~/.ssh/greengrid_aws -L 3000:127.0.0.1:3000 ubuntu@"$EC2_IP"
```

Browse to `http://127.0.0.1:3000`. Sign in as `admin` using the password in the EC2 VM's `.env`. Verify the Prometheus target, dashboard panels and alert rules. Do not expose TCP/3000 or TCP/9090 through the AWS Security Group.

## 8. Rollback and cleanup

For application rollback:
1. Preserve logs: `sudo docker compose logs --no-color > incident-logs.txt`.
2. Identify the last known-good Git commit and image tag from deployment records.
3. Restore the known-good revision or immutable image tag.
4. Recreate services and run health checks.
5. Verify Prometheus target health and Grafana dashboard recovery.
6. Record timestamps, evidence, impact, root cause and reviewer approval in `docs/incident-report.md`.

Do not use `latest` as the only rollback reference. Record immutable Git commit/image identifiers for each release.

Do not run `terraform destroy` without explicit approval and confirmation that required evidence and backups have been retained.
