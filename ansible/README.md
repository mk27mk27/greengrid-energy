# Ansible host configuration

Run Ansible from the private online VM after Terraform has provisioned the Ubuntu EC2 instance and SSH is available.

## Controller setup

```bash
sudo apt-get update
sudo apt-get install -y ansible
cp ansible/inventory/hosts.yml.example ansible/inventory/hosts.yml
```

Edit the inventory with the EC2 public IP from `terraform-aws`. The target user is `ubuntu`; keep the SSH private key on the operator VM and never commit it.

## Validate and configure

```bash
ansible-inventory -i ansible/inventory/hosts.yml --graph
ansible greengrid -i ansible/inventory/hosts.yml -m ping
ansible-playbook -i ansible/inventory/hosts.yml ansible/playbook.yml --syntax-check
ansible-playbook -i ansible/inventory/hosts.yml ansible/playbook.yml --check --diff
ansible-playbook -i ansible/inventory/hosts.yml ansible/playbook.yml
```

The playbook installs Docker Engine, the Compose plugin and Nginx, then creates the deployment directory under the Ubuntu user's home directory. It does not deploy the application; that is a separate runbook step.

## Operational checks

```bash
ansible greengrid -i ansible/inventory/hosts.yml -a "docker --version"
ansible greengrid -i ansible/inventory/hosts.yml -a "docker compose version"
```

Keep SSH restricted to the operator source CIDR. Do not open Prometheus or Grafana ports publicly.
