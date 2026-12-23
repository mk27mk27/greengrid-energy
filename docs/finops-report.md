# GreenGrid Energy – FinOps Report

## Status

No infrastructure has been deployed yet. Actual billing and utilization are therefore not available. Populate the table after provisioning; do not fabricate billing values.

| Resource | Estimated monthly cost | Utilization evidence | Recommendation | Approval |
|---|---:|---|---|---|
| Azure Linux VM | To be priced | CPU and uptime metrics | Deallocate when unused; right-size based on evidence | Pending |
| Managed OS disk | To be priced | Disk size and IOPS | Use an appropriately sized Standard SSD/HDD where permitted | Pending |
| Public IP | To be priced | Required access hours | Remove or replace with private access when possible | Pending |
| Storage Account | To be priced | Stored GB and transactions | Apply lifecycle and retention policies | Pending |
| Monitoring | To be priced | Metrics/log ingestion | Keep retention and scrape interval proportionate | Pending |

## Estimation method

Use the Azure Pricing Calculator with the confirmed subscription region, VM SKU, disk type/size, public IP, storage redundancy and expected monthly hours. Clearly distinguish estimates from actual billing.

## Approval and cleanup

- Obtain human approval before resizing or deleting resources.
- Export evidence and required backups before cleanup.
- Use `terraform plan -destroy` for review before any approved destroy.
- Do not delete shared or unrelated training resources.
