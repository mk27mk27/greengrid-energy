# GreenGrid Energy – FinOps Report

## Deployment status

No AWS deployment or billing evidence is recorded in this repository yet. Do not treat estimates as actual spend.

| Resource | Estimate | Actual cost | Evidence | Control |
|---|---:|---:|---|---|
| EC2 instance | Pending pricing | Not available | AWS Cost Explorer / billing export | Stop when idle; right-size from measured metrics |
| EBS root volume | Pending pricing | Not available | EC2 volume inventory | Use the required volume size and gp3 |
| Public IPv4 | Pending pricing | Not available | EC2 address inventory | Release unused public IPv4 addresses |
| S3 storage and requests | Pending pricing | Not available | S3 storage and request metrics | Apply approved lifecycle and retention |
| Data transfer | Pending pricing | Not available | AWS billing data | Avoid unnecessary outbound transfer |
| Monitoring | Pending pricing | Not available | Prometheus retention and ingestion | Keep scrape interval/retention proportionate |

## Required process

1. Confirm region, EC2 instance type, EBS volume, public IPv4, S3 storage and expected monthly uptime.
2. Estimate using the AWS Pricing Calculator.
3. Record estimate date, currency and assumptions.
4. After deployment, compare actual AWS billing data with the estimate.
5. Capture CPU, memory, uptime, disk and monitoring retention evidence.
6. Recommend right-sizing or stopping resources based on measured usage.

## Guardrails

Obtain approval before deleting, resizing or changing billable resources. Preserve evidence and backups before approved cleanup. Never invent actual cost, savings or utilization figures.
