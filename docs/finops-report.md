# GreenGrid Energy – FinOps Report

## Deployment status

No Azure deployment or billing evidence is recorded in this repository yet. Do not treat estimates as actual spend.

| Resource | Estimate | Actual cost | Evidence | Control |
|---|---:|---:|---|---|
| Linux VM | Pending pricing | Not available | Azure Cost Management export | Deallocate when idle; right-size from metrics |
| Managed OS disk | Pending pricing | Not available | Disk configuration | Select suitable disk tier |
| Public IP | Pending pricing | Not available | Resource inventory | Remove or privatise when possible |
| Storage | Pending pricing | Not available | Capacity/transaction metrics | Lifecycle and retention |
| Monitoring | Pending pricing | Not available | Prometheus retention and ingestion | Keep scrape interval/retention proportionate |

## Required process

1. Confirm region, VM SKU, disk, public IP, storage redundancy and monthly uptime.
2. Estimate using the Azure Pricing Calculator.
3. Record estimate date, currency and assumptions.
4. After deployment, compare actual Cost Management data with the estimate.
5. Capture CPU, memory, uptime, disk and monitoring retention evidence.
6. Recommend right-sizing or deallocation based on measured usage.

## Guardrails

Obtain approval before deleting, resizing or changing billable resources. Preserve evidence and backups before approved cleanup. Never invent actual cost, savings or utilization figures.
