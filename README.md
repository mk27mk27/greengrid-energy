# GreenGrid Energy – Solar Farm Operations and Reliability Portal

A solo Azure DevOps/SRE capstone that delivers an operations portal for three synthetic solar facilities.

## Business scenario

| Facility | Current generation | Target | State |
|---|---:|---:|---|
| Coimbatore Solar Park | 480 kW | 500 kW | Operational |
| Madurai Solar Park | 210 kW | 350 kW | Warning |
| Tirunelveli Solar Park | 0 kW | 400 kW | Offline |
| **Total** | **690 kW** | **1,250 kW** | **One offline facility** |

The portal exposes facility status, generation and service health. Values are synthetic case-study data, not live telemetry.

## Technology

- Azure, Terraform and Ansible
- Python Flask and Docker Compose
- GitHub Actions
- Prometheus and Grafana
- Azure Storage for approved backup/artifact use

## Target delivery stages

1. Azure foundation in the existing `RG-Birlasoft17`
2. Ansible host configuration
3. Flask application and tests
4. Docker image and Compose deployment
5. Prometheus metrics, Grafana dashboard and alert rules
6. CI validation/build workflow and controlled deployment
7. Incident simulation, rollback, backup, security and FinOps evidence

## Solo responsibilities

The repository owner performs solution architecture, infrastructure, application, DevOps and SRE work. Independent review/approval is requested from an authorized trainer when required; self-review is not represented as peer approval.

## Repository status

Code and workflows are being prepared through staged pull requests. Passing CI validates code only; it does not prove Azure deployment or live service health. Deployment is complete only after real evidence is recorded.

## Security

Do not commit credentials, access tokens, private keys, `terraform.tfvars`, Terraform state, plan files, or monitoring secrets. Use the private online VM as the operator workstation and protect its local files.
