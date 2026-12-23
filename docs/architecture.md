# GreenGrid Energy – Target Architecture

## Business objective

Deliver a cloud-hosted operations portal for three synthetic solar facilities and demonstrate infrastructure as code, configuration management, container delivery, CI/CD, observability, incident response, security and FinOps.

## Logical architecture

```mermaid
flowchart TB
  Dev[Developer on private VM] --> Git[GitHub feature branches and pull requests]
  Git --> Actions[GitHub Actions]
  Actions --> Validate[Terraform, Python and configuration checks]
  Actions --> Image[Build and publish versioned container image]
  Image --> Deploy[Manual approved deployment to Azure VM]
  subgraph Azure["Azure - existing RG-Birlasoft17"]
    VNet[VNet 10.20.0.0/16]
    Subnet[App subnet 10.20.1.0/24]
    NSG[Network Security Group]
    VM[Ubuntu Linux VM]
    Docker[Docker Engine and Compose]
    Flask[Flask Solar Operations Portal]
    Prom[Prometheus]
    Graf[Grafana]
    Storage[Storage Account for backups and artifacts]
    VNet --> Subnet --> NSG --> VM
    VM --> Docker
    Docker --> Flask
    Docker --> Prom
    Docker --> Graf
    VM --> Storage
    Prom -->|scrapes /metrics| Flask
  end
  Deploy --> VM
```

CI validates and builds artifacts; deployment remains a separately approved action. The architecture is a target until deployment evidence is captured.

## Azure resource design

Terraform references the pre-existing `RG-Birlasoft17`; it does not create or delete the resource group. The resource group location is authoritative. Confirm it before setting the Terraform region variable.

| Component | Design | Purpose |
|---|---|---|
| Resource Group | Existing `RG-Birlasoft17` | Keep all capstone resources within assigned Contributor scope |
| VNet | `10.20.0.0/16` | Isolated workload network |
| Subnet | `10.20.1.0/24` | Application host |
| NSG | SSH restricted to operator CIDR; HTTP/HTTPS ingress | Network filtering |
| Linux VM | Ubuntu 22.04, SSH key only | Docker host and Ansible target |
| Managed Identity | System-assigned | Future passwordless Azure access |
| Storage Account | TLS 1.2+, private blobs, versioning and soft delete | Backup/artifact destination |
| Docker Compose | Flask, Prometheus, Grafana | Repeatable application and monitoring runtime |

The VNet CIDR is a proposed example, not a universal requirement. Check for overlap with existing/connected networks before apply.

## Traffic and monitoring

- TCP/22 is restricted to the operator's current public IP as a /32.
- TCP/80 and TCP/443 are application ingress. Configure TLS before claiming HTTPS is active.
- Prometheus TCP/9090 and Grafana TCP/3000 are not opened to the public internet.
- Access monitoring through an SSH tunnel or private connectivity.
- Prometheus scrapes the Flask `/metrics` endpoint; Grafana reads Prometheus as its data source.
- Never publish Grafana's default credentials. Set credentials through a VM-local environment file with restrictive permissions.

## Delivery workflow

1. Create a feature branch from the preceding approved branch.
2. Make a focused change and commit it.
3. Open a PR to the previous stage branch; run CI.
4. Review the diff and checks; obtain trainer review where required.
5. Merge PRs in dependency order.
6. On the private VM, pull the approved branch and run Terraform plan.
7. Review plan, confirm cost/quota/network scope, then request approval before apply.
8. Configure the VM with Ansible, deploy Docker Compose, verify health and metrics.
9. Capture evidence and complete incident, backup and FinOps records.

## Security and access boundaries

- Never commit credentials, private SSH keys, `terraform.tfvars`, Terraform state, plan files, or Grafana secrets.
- Use SSH public-key authentication. Do not enable password SSH.
- Restrict NSG rules to required ports and sources.
- Keep monitoring endpoints private.
- Do not assume subscription-level RBAC permissions; the current Contributor role is scoped to the assigned resource group.
- Terraform CI uses `terraform init -backend=false` and does not authenticate to Azure or provision resources.

## Cost and operational controls

Price VM, disk, public IP, storage and monitoring before provisioning. Record estimates separately from actual billing. Deallocate the VM when unused, preserve required evidence/backups, and only destroy capstone resources after explicit approval.

## AWS-to-Azure mapping

| AWS | Azure |
|---|---|
| VPC | VNet |
| Security Group | NSG |
| EC2 | Azure VM |
| IAM instance role | Managed Identity + RBAC |
| S3 | Blob Storage |
| CloudWatch | Azure Monitor |
| EBS | Managed Disk |
| Systems Manager | VM Run Command / Azure Arc (depending on scenario) |

## Solo delivery and governance

The repository owner implements the architecture, infrastructure, application, automation and operations. A solo author can perform a self-review but cannot claim independent peer approval. Use a trainer/authorized reviewer for approval gates required by the case study.
