# Flask solar operations portal

The app uses synthetic case-study values for Coimbatore, Madurai and Tirunelveli. It provides `/`, `/health`, `/api/facilities` and `/metrics`.

## Local validation

```bash
python3 -m venv .venv
. .venv/bin/activate
pip install -r app/requirements.txt
cd app && python -m unittest discover -s tests -v
```

## Build and run with Docker Compose

From repository root:

```bash
docker compose build app
docker compose up -d app
docker compose ps
curl -fsS http://127.0.0.1:8000/health
curl -fsS http://127.0.0.1:8000/metrics | head
```

The service binds to loopback on the host. Use a reverse proxy for public web access; do not publish metrics publicly.
