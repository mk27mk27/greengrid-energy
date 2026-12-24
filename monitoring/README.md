# Prometheus and Grafana

Prometheus scrapes the Flask `/metrics` endpoint every 15 seconds. Grafana is provisioned with Prometheus as its default data source and imports the GreenGrid overview dashboard automatically.

## Configure secrets on the AWS EC2 instance

From the repository root on the EC2 instance:

```bash
cp .env.example .env
openssl rand -base64 32
nano .env
chmod 600 .env
```

Replace the placeholder with the generated random value. Do not commit `.env`.

## Start and verify

```bash
sudo docker compose config
sudo docker compose up -d --build
sudo docker compose ps
curl -fsS http://127.0.0.1:8000/health
curl -fsS http://127.0.0.1:9090/-/ready
```

Open Grafana through an SSH tunnel from the operator workstation:

```bash
ssh -i ~/.ssh/greengrid_aws -L 3000:127.0.0.1:3000 ubuntu@EC2_PUBLIC_IP
```

Then browse to `http://127.0.0.1:3000`. Sign in with username `admin` and the password stored in the EC2-local `.env` file.

## Prometheus checks

- Targets: `http://127.0.0.1:9090/targets`
- Total generation: `sum(greengrid_generation_kw)`
- Requests/sec: `sum(rate(greengrid_http_requests_total[5m]))`
- App availability: `up{job="greengrid-app"}`

The facility metrics are synthetic case-study values. The Tirunelveli zero-generation alert is expected by the scenario and should be interpreted as a business warning, not automatically as an application outage.

Prometheus and Grafana ports are bound to host loopback and must not be exposed in the AWS Security Group.
