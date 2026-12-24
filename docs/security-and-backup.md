# Security and Backup Controls

## Security checklist

- SSH key authentication only; the EC2 Security Group restricts TCP/22 to the operator's current public /32.
- Public HTTP is served through Nginx. Do not claim HTTPS is active until TLS is configured and verified.
- No public inbound access to Grafana or Prometheus.
- Grafana password is stored in an EC2-local `.env` file with mode 0600; never commit it.
- Docker image runs as a non-root user and root filesystem is read-only for the Flask service.
- Terraform state, plan files, private keys, credentials and environment files are excluded from Git.
- EC2 obtains project S3 access through an IAM instance profile; do not store long-lived AWS access keys on the instance.
- S3 public access is blocked, server-side encryption is enabled, and bucket versioning is enabled.
- Review dependency and container image updates before adoption.

## Backup approach

The current Compose deployment uses named volumes for Prometheus and Grafana. For a consistent backup:
1. Record the backup time and deployed Git commit.
2. Stop or quiesce services before copying volume data.
3. Archive Prometheus and Grafana data to a protected local staging directory.
4. Upload the archive to the project S3 bucket using the EC2 instance profile after confirming the role policy and bucket configuration.
5. Verify the uploaded object and periodically test restore into an isolated environment.
6. Apply retention only after confirming case-study requirements and cost.

No backup is considered successful until restore verification is documented. The Terraform code provisions the S3 destination and a scoped EC2 role policy, but an actual scheduled upload and restore test are not yet implemented. Do not claim automated backup is active until upload and restore evidence exists.
