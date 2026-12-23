# GreenGrid Energy – Architecture and Infrastructure Design

## Business objective

Provide a lightweight operational portal for three synthetic solar facilities. The primary engineering objective is to demonstrate the infrastructure lifecycle rather than build a complex business application.

## Proposed Azure architecture

```mermaid
flowchart TB
    Dev[Developer] --> Repo[GitHub repository]
    Repo --> CI[GitHub Actions]
    CI --> Tests[Application and Terraform validation]
    Tests --> Artifact[Versioned Docker image]
    Artifact --> VM[Azure Linux VM]
    subgraph Azure[Azure subscription]
      RG[Resource Group]
      VNet[VNet 10.20.0.0/16]
      Subnet[Application subnet 10.20.1.0/24]
      NSG[Network Security Group]
      VM
      Storage[Storage Account - artifacts and backups]
      MI[System-assigned managed identity]
      Prom[Prometheus]
      Graf[Grafana]
      VNet --> Subnet --> NSG --> VM
      VM --> MI
      VM --> Storage
      VM --> Prom --> Graf
    end
```

The diagram is a target design. Actual deployment evidence must be added after provisioning.

## Resource inventory

| Resource | Proposed name | Purpose |
|---|---|---|
| Resource Group | rg-greengrid-dev | Lifecycle and cost grouping |
| VNet | vnet-greengrid-dev | Network boundary |
| Subnet | snet-greengrid-dev-app | Application workload |
| NSG | nsg-greengrid-dev | Inbound filtering |
| Public IP | pip-greengrid-dev | Controlled remote access |
| Linux VM | vm-greengrid-dev-01 | Docker and application runtime |
| Storage Account | generated unique name | Artifacts and recovery files |
| Managed Identity | System-assigned VM identity | Passwordless Azure identity |

All resources receive Project, Team, Environment and ManagedBy tags.

## Network design

- VNet: 10.20.0.0/16
- Application subnet: 10.20.1.0/24
- SSH (TCP/22): allowed only from the operator's explicitly supplied public CIDR.
- HTTP (TCP/80) and HTTPS (TCP/443): application ingress. HTTP should redirect to HTTPS once TLS is configured.
- Prometheus (TCP/9090) and Grafana (TCP/3000): not exposed to the public internet. Access through an SSH tunnel or private network.
- No database is required by the capstone.
- Do not deploy into a CIDR range already used by a connected network.

## Security decisions and limitations

- Linux password authentication is disabled; SSH public-key authentication is used.
- The VM has a system-assigned managed identity.
- The storage account disables public nested-item access and shared-key authentication, enforces TLS 1.2+, and enables blob versioning and soft deletion.
- The VM has a Standard public IP for the training demonstration. Restrict inbound rules and remove the public IP or use Bastion/private access for a production deployment.
- Terraform state is not stored in Git. Start with a protected local state only when necessary; migrate to an Azure Blob backend with Entra ID authentication and blob lease locking after the storage backend and permissions are approved.
- Role assignments, diagnostic settings, backup vaults and private endpoints may require additional subscription permissions and may add cost. Do not assume those permissions exist.

## Estimated cost approach

No price is claimed in this design because billing region, VM SKU availability, uptime, disk size, public IP, storage, monitoring ingestion and sandbox discounts must be confirmed. Before apply:
1. Confirm the actual VM SKU and region.
2. Price the VM, managed disk, public IP and storage in the Azure Pricing Calculator.
3. Estimate monitoring ingestion and storage retention.
4. Record monthly cost and utilization in docs/finops-report.md.
5. Stop/deallocate the VM when not in use and run Terraform destroy only after preserving evidence and obtaining approval.

## AWS-to-Azure service mapping

| AWS | Azure equivalent |
|---|---|
| VPC | Virtual Network (VNet) |
| Subnet | Subnet |
| Security Group | Network Security Group (NSG) |
| EC2 | Azure Virtual Machine |
| IAM Instance Profile / Role | Managed Identity + Azure RBAC |
| S3 | Azure Blob Storage |
| CloudWatch | Azure Monitor |
| EBS | Managed Disks |
| Route Table | Route Table |
| Systems Manager | Azure VM Run Command / Azure Arc (context-dependent) |

## Solo delivery and review

The repository owner performs all project roles. Record self-review as self-review. Obtain trainer or authorized reviewer approval for the incident recovery/change gate; do not represent self-approval as independent approval.
