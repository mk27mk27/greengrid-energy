# Ansible host configuration

Run Ansible from the private online VM after Terraform has provisioned the Linux VM and SSH is available.

## Controller setup

```bash
sudo apt-get update
sudo apt-get install -y ansible
cp ansible/inventory/hosts.yml.example ansible/inventory/hosts.yml
```

Edit the inventory with the real Terraform output IP. Keep the private key on the VM and never commit it.

## Validate and configure

```bash
ansible-inventory -i ansible/inventory/hosts.yml --graph
ansible greengrid -i ansible/inventory/hosts.yml -m ping
ansible-playbook -i ansible/inventory/hosts.yml ansible/playbook.yml --syntax-check
ansible-playbook -i ansible/inventory/hosts.yml ansible/playbook.yml --check --diff
ansible-playbook -i ansible/inventory/hosts.yml ansible/playbook.yml
```

The playbook installs Docker Engine and the Compose plugin, enables Docker and creates `/opt/greengrid`. It does not deploy the application; that is a later stage.

## Operational checks

```bash
ansible greengrid -i ansible/inventory/hosts.yml -a "docker --version"
ansible greengrid -i ansible/inventory/hosts.yml -a "docker compose version"
```

Keep SSH restricted to the operator source CIDR. Do not open Prometheus or Grafana ports publicly.
