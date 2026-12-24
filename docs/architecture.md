# GreenGrid Energy – AWS Target Architecture

## Business objective

Deliver a cloud-hosted operations portal for three synthetic solar facilities and demonstrate infrastructure as code, configuration management, container delivery, CI/CD, observability, incident response, security and FinOps.

## Logical architecture

```mermaid
flowchart TB
  Dev[Developer on private VM] --> Git[GitHub feature branches and pull requests]
  Git --> Actions[GitHub Actions]
  Actions --> Validate[Terraform, Python, Docker and Ansible checks]
  Actions --> Review[Reviewed deployment change]
  Review --> Deploy[Operator-approved deployment]
  subgraph AWS["AWS ap-south-1 - Mumbai"]
    VPC[VPC 10.60.0.0/16]
    Subnet[Public subnet 10.60.1.0/24]
    IGW[Internet Gateway and route table]
    SG[Security Group]
    EC2[Ubuntu 22.04 EC2]
    IAM[IAM instance profile]
    S3[Private versioned S3 backup bucket]
    Docker[Docker Engine and Compose]
    Flask[Flask Solar Operations Portal]
    Prom[Prometheus]
    Graf[Grafana]
    VPC --> Subnet --> IGW
    Subnet --> SG --> EC2
    EC2 --> IAM
    EC2 --> Docker
    Docker --> Flask
    Docker --> Prom
    Docker --> Graf
    EC2 --> S3
    Prom -->|scrapes /metrics| Flask
  end
  Deploy --> EC2
```

CI validates code and builds the application image; deployment remains a separately approved action. The architecture is a target until deployment evidence is captured.

## AWS resource design

| Component | Design | Purpose |
|---|---|---|
| Region | `ap-south-1` | Mumbai deployment region |
| VPC | `10.60.0.0/16` | Dedicated workload network; selected after reviewing the listed VPC CIDRs |
| Public subnet | `10.60.1.0/24` | Application host |
| Internet Gateway and route table | Public default route | EC2 package/image access and public HTTP |
| Security Group | SSH restricted to operator /32; HTTP ingress | Network filtering |
| EC2 | Ubuntu 22.04, SSH key only, encrypted gp3 root volume | Docker host and Ansible target |
| IAM instance profile | EC2 trust role with scoped S3 bucket access | Passwordless access to the project backup bucket |
| S3 | Public access blocked, SSE-S3 encryption and versioning | Backup destination; restore must be tested |
| Docker Compose | Flask, Prometheus, Grafana | Repeatable application and monitoring runtime |

The VPC CIDR is a proposed dedicated address range. Recheck for overlap with connected networks before apply. The instance type and IAM permissions must be confirmed against the training account's service restrictions and quotas before provisioning.

## Traffic and monitoring

- TCP/22 is restricted to the operator's current public IP as a /32.
- TCP/80 is the public Nginx application endpoint.
- HTTPS is not enabled until a TLS certificate and Nginx TLS configuration are deployed.
- Prometheus TCP/9090 and Grafana TCP/3000 are not opened to the public internet.
- Access monitoring through an SSH tunnel or private connectivity.
- Prometheus scrapes the Flask `/metrics` endpoint; Grafana reads Prometheus as its data source.
- Never publish Grafana credentials. Set credentials through a VM-local environment file with restrictive permissions.

## Delivery workflow

1. Create a feature branch from the approved base branch.
2. Make a focused change and commit it.
3. Open a PR and run CI.
4. Review the diff and checks; obtain trainer review where required.
5. Merge only after approval.
6. On the private VM, fetch the approved branch and run Terraform plan.
7. Review plan, confirm cost/quota/network scope and IAM permissions, then request approval before apply.
8. Configure EC2 with Ansible, deploy Docker Compose, verify health and metrics.
9. Capture evidence and complete incident, backup and FinOps records.

## Security and access boundaries

- Never commit credentials, private SSH keys, `terraform.tfvars`, Terraform state, plan files, or Grafana secrets.
- Use SSH public-key authentication. Do not enable password SSH.
- Restrict Security Group rules to required ports and sources.
- Keep monitoring endpoints private.
- EC2 accesses S3 through an instance profile; do not place AWS access keys on the instance.
- Terraform CI uses `terraform init -backend=false` and does not authenticate to AWS or provision resources.

## Cost and operational controls

Estimate EC2, EBS, public IPv4, S3 and data-transfer costs before provisioning. Record estimates separately from actual billing. Stop or terminate the EC2 instance when unused, preserve required evidence/backups, and only destroy capstone resources after explicit approval.

## Cloud service mapping

| Previous Azure component | AWS replacement |
|---|---|
| VNet | VPC |
| Subnet | Subnet |
| Network Security Group | Security Group |
| Azure VM | EC2 |
| Managed Identity | IAM instance profile and role |
| Blob Storage / Storage Account | S3 |
| Azure Monitor | CloudWatch (optional future extension) |
| Managed Disk | EBS |
| Azure Run Command | AWS Systems Manager (optional future extension) |

## Solo delivery and governance

The repository owner implements the architecture, infrastructure, application, automation and operations. A solo author can perform a self-review but cannot claim independent peer approval. Use a trainer/authorized reviewer for approval gates required by the case study.
