# Deployment Runbook

This runbook is executed from the private online VM. The GitHub Actions workflow validates code and builds the image; it does not authenticate to Azure or deploy to the VM.

## 1. Preconditions

- Required PRs merged into `main` in dependency order.
- Azure CLI authenticated to the intended tenant/subscription.
- Existing resource group, location, quota and network address space confirmed.
- Terraform plan reviewed and cost checks completed.
- Approval obtained before `terraform apply`.
- SSH private key remains on the private operator VM.

## 2. Azure authentication and Terraform

```bash
az login --use-device-code --tenant 09af093f-06a6-4805-be6d-453be6a1a85e
az account show --query "{tenant:tenantId,subscription: name,id:id}" --output table
az group show --name RG-Birlasoft17 --query "{name:name,location:location}" --output table
az network vnet list --query "[].{name:name,prefix:addressSpace.addressPrefixes}" --output table
```

Create the SSH key if it does not already exist:

```bash
mkdir -p ~/.ssh && chmod 700 ~/.ssh
ssh-keygen -t ed25519 -f ~/.ssh/greengrid_azure -C "greengrid-capstone"
chmod 600 ~/.ssh/greengrid_azure
curl -4 https://api.ipify.org
```

Copy the example variables and edit them locally:

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars
```

Set the actual subscription ID, `RG-Birlasoft17`, the contents of `~/.ssh/greengrid_azure.pub`, and your public IP with `/32`. Confirm `vm_size` availability before proceeding.

```bash
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out=tfplan
terraform show tfplan
```

Review every proposed create/update/destroy. Apply only after explicit approval:

```bash
terraform apply tfplan
terraform output
```

Do not commit `terraform.tfvars`, `tfplan`, state files or private keys.

## 3. Configure the Azure VM with Ansible

Return to the repository root. Install Ansible on the private operator VM if required:

```bash
sudo apt-get update
sudo apt-get install -y ansible
cp ansible/inventory/hosts.yml.example ansible/inventory/hosts.yml
```

Set the inventory host IP to the Terraform output and keep the SSH key path correct. Verify SSH connectivity and host identity:

```bash
VM_IP="$(cd terraform && terraform output -raw vm_public_ip)"
ssh -i ~/.ssh/greengrid_azure azureadmin@"$VM_IP"
```

After verifying the host fingerprint and confirming login, exit the SSH session and run:

```bash
ansible-playbook -i ansible/inventory/hosts.yml ansible/playbook.yml --syntax-check
ansible-playbook -i ansible/inventory/hosts.yml ansible/playbook.yml --check --diff
ansible-playbook -i ansible/inventory/hosts.yml ansible/playbook.yml
```

The playbook installs Docker Engine, the Compose plugin and Nginx. It creates `/home/azureadmin/greengrid` for deployment and configures Nginx to proxy HTTP traffic to the loopback-only Flask service on port 8000. HTTPS/TLS is not configured by this playbook.

## 4. Transfer application files and configure secrets

From the repository root on the private operator VM:

```bash
VM_IP="$(cd terraform && terraform output -raw vm_public_ip)"
rsync -az \
  --exclude='.git/' \
  --exclude='.env' \
  --exclude='ansible/inventory/hosts.yml' \
  --exclude='terraform/terraform.tfvars' \
  --exclude='terraform/.terraform/' \
  --exclude='terraform/*.tfstate*' \
  --exclude='terraform/*.tfplan' \
  ./ azureadmin@"$VM_IP":/home/azureadmin/greengrid/
```

Create the Grafana secret on the private operator VM and copy only the environment file to the target:

```bash
cp .env.example .env
openssl rand -base64 32
nano .env
chmod 600 .env
scp -i ~/.ssh/greengrid_azure .env azureadmin@"$VM_IP":/home/azureadmin/greengrid/.env
```

Set the generated value as `GRAFANA_ADMIN_PASSWORD`. Do not commit or paste the secret into chat.

## 5. Start Docker Compose on the Azure VM

```bash
ssh -i ~/.ssh/greengrid_azure azureadmin@"$VM_IP"
cd ~/greengrid
chmod 600 .env
sudo docker compose config --quiet
./scripts/deploy-compose.sh
sudo docker compose ps
sudo docker compose logs --tail=100
```

## 6. Verify the service and monitoring

```bash
./scripts/health-check.sh
curl -fsS http://127.0.0.1:8000/api/facilities
curl -fsS http://127.0.0.1:8000/metrics | grep greengrid_generation_kw
curl -fsS http://127.0.0.1:9090/-/ready
```

Access Grafana through an SSH tunnel from the private operator VM:

```bash
ssh -i ~/.ssh/greengrid_azure -L 3000:127.0.0.1:3000 azureadmin@"$VM_IP"
```

Browse to `http://127.0.0.1:3000`. Sign in as `admin` using the password in the target VM's `.env`. Verify the Prometheus target, dashboard panels and alert rules. Do not expose TCP/3000 or TCP/9090 through the Azure NSG.

## 7. Rollback

1. Preserve logs: `sudo docker compose logs --no-color > incident-logs.txt`.
2. Identify the last known-good Git commit and image tag from deployment records.
3. Transfer the known-good revision or restore its immutable image tag.
4. Recreate services and run the health checks.
5. Verify Prometheus target health and Grafana dashboard recovery.
6. Record timestamps, evidence, impact, root cause and reviewer approval in `docs/incident-report.md`.

Do not rely on `latest` as the only rollback reference. Record immutable Git commit/image identifiers for each release.
