# Security and Backup Controls

## Security checklist

- SSH key authentication only; NSG SSH source restricted to the operator's current public /32.
- No public inbound access to Grafana or Prometheus.
- Grafana password is stored in VM-local `.env` with mode 0600; never commit it.
- Docker image runs as a non-root user and root filesystem is read-only for the Flask service.
- Terraform state, plan files, private keys, credentials and environment files are excluded from Git.
- Use managed identity and narrowly scoped RBAC if Azure API access is introduced.
- Review dependency and container image updates before adoption.

## Backup approach

The current Compose deployment uses named volumes for Prometheus and Grafana. For a consistent backup:
1. Record the backup time and deployed Git commit.
2. Stop or quiesce services before copying volume data.
3. Archive Prometheus and Grafana data to a protected local staging directory.
4. Upload to the approved private Azure Blob container using Entra ID/managed identity once storage permissions are configured.
5. Verify the uploaded object and periodically test restore into an isolated environment.
6. Apply retention only after confirming case-study requirements and cost.

No backup is considered successful until restore verification is documented. Do not claim Azure Blob backup is active until identity permissions, container, upload and restore have been tested.
