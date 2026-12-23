# GreenGrid Energy – Solar Farm Operations and Reliability Portal

A solo implementation of the GreenGrid Energy integrated infrastructure mini capstone.

## Project scope

Deliver a cloud-hosted solar operations portal and demonstrate infrastructure provisioning, configuration management, application testing, containerisation, CI/CD, monitoring, incident recovery, security, backup, FinOps and AI-assisted operations.

## Planned technology stack

- Microsoft Azure
- Terraform
- Ansible
- Python Flask
- Docker
- GitHub Actions
- Prometheus and Grafana

## Solar facility dataset

| Facility | Generation | Target | Status |
|---|---:|---:|---|
| Coimbatore Solar Park | 480 kW | 500 kW | Operational |
| Madurai Solar Park | 210 kW | 350 kW | Warning |
| Tirunelveli Solar Park | 0 kW | 400 kW | Offline |

Expected total generation: **690 kW**.  
Expected offline facilities: **1**.

## Solo project responsibilities

The repository owner performs the Solution Architect, Infrastructure Engineer, DevOps Engineer, SRE/Operations Engineer and Client Communication responsibilities. Independent approval for changes and incident recovery will be obtained from an authorized trainer or reviewer where required.

## Repository status

The repository is being initialized. Deployment is not yet claimed.

## Security

Never commit credentials, private keys, access tokens, local Terraform state, or sensitive plan files. Use approved identity federation and secret management.

## Implementation sequence

1. Architecture and Azure access validation
2. Terraform infrastructure
3. Ansible configuration
4. Flask application and automated tests
5. Docker and CI/CD
6. Prometheus, Grafana and alerts
7. Incident simulation, rollback and RCA
8. Security, backup, FinOps, AIOps and runbook
