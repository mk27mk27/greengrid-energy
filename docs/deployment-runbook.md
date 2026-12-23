# Deployment Runbook

This runbook is executed manually from the private online VM. GitHub Actions validates code and builds the container; it does not log in to Azure or deploy to the VM.

## Preconditions

- Required PRs merged in dependency order.
- Azure CLI authenticated to the intended tenant/subscription.
- Existing resource group and VM confirmed.
- Terraform plan reviewed and cost/quota/network checks completed.
- Human approval obtained before `terraform apply`.
- SSH private key remains on the operator VM.

## Terraform

```bash
cd ~/greengrid-energy/terraform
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

Do not commit `tfplan`, state files or `terraform.tfvars`.

## Configure host with Ansible

From repository root:

```bash
cp ansible/inventory/hosts.yml.example ansible/inventory/hosts.yml
# Edit the inventory with the actual VM public IP.
ansible-playbook -i ansible/inventory/hosts.yml ansible/playbook.yml --syntax-check
ansible-playbook -i ansible/inventory/hosts.yml ansible/playbook.yml --check --diff
ansible-playbook -i ansible/inventory/hosts.yml ansible/playbook.yml
```

## Deploy application and monitoring

```bash
cp .env.example .env
openssl rand -base64 32
# Put the generated value in .env as GRAFANA_ADMIN_PASSWORD.
chmod 600 .env
docker compose config --quiet
./scripts/deploy-compose.sh
docker compose ps
docker compose logs --tail=100
```

## Verify

```bash
./scripts/health-check.sh
curl -fsS http://127.0.0.1:8000/api/facilities
curl -fsS http://127.0.0.1:8000/metrics | grep greengrid_generation_kw
```

Use an SSH tunnel to access Grafana at `http://127.0.0.1:3000`. Confirm Prometheus target health, dashboard panels and alert rules. Do not open TCP/3000 or TCP/9090 publicly.

## Rollback

1. Stop and preserve logs: `docker compose logs --no-color > incident-logs.txt`.
2. Identify the last known-good Git commit or image tag from deployment records.
3. Check out the approved prior revision (or restore the recorded image tag).
4. Run `docker compose up -d --no-build` only when the prior image is available locally; otherwise rebuild the known-good revision.
5. Run health checks and verify Prometheus targets.
6. Record timestamps, evidence, impact and approval in `docs/incident-report.md`.

Do not use `latest` as the only rollback reference. Record immutable Git commit/image identifiers for each release.
