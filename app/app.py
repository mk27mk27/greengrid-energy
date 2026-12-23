from flask import Flask, jsonify, render_template_string, Response
from prometheus_client import Counter, Gauge, generate_latest, CONTENT_TYPE_LATEST

app = Flask(__name__)
REQUESTS = Counter("greengrid_http_requests_total", "HTTP requests", ["endpoint"])
GENERATION = Gauge("greengrid_generation_kw", "Synthetic generation by facility", ["facility"])
FACILITIES = [
    {"name": "Coimbatore Solar Park", "generation_kw": 480, "target_kw": 500, "status": "Operational"},
    {"name": "Madurai Solar Park", "generation_kw": 210, "target_kw": 350, "status": "Warning"},
    {"name": "Tirunelveli Solar Park", "generation_kw": 0, "target_kw": 400, "status": "Offline"},
]
for facility in FACILITIES:
    GENERATION.labels(facility=facility["name"]).set(facility["generation_kw"])

PAGE = """<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>GreenGrid Energy</title><style>body{font-family:Arial,sans-serif;margin:40px;background:#f4f7f5;color:#17251d}h1{color:#176b45}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(230px,1fr));gap:16px}.card{background:white;padding:20px;border-radius:12px;box-shadow:0 2px 10px #0001}.status{font-weight:bold}</style></head><body><h1>GreenGrid Energy</h1><p>Solar Farm Operations Portal · Synthetic case-study data</p><section class="grid">{% for f in facilities %}<article class="card"><h2>{{f.name}}</h2><p><strong>{{f.generation_kw}} kW</strong> / {{f.target_kw}} kW</p><p class="status">{{f.status}}</p></article>{% endfor %}</section><p>Total generation: <strong>{{total}} kW</strong> · Offline facilities: <strong>{{offline}}</strong></p></body></html>"""

@app.get("/")
def index():
    REQUESTS.labels(endpoint="/").inc()
    return render_template_string(PAGE, facilities=FACILITIES,
        total=sum(x["generation_kw"] for x in FACILITIES),
        offline=sum(x["status"] == "Offline" for x in FACILITIES))

@app.get("/health")
def health():
    REQUESTS.labels(endpoint="/health").inc()
    return jsonify(status="healthy", service="greengrid-portal"), 200

@app.get("/api/facilities")
def facilities():
    REQUESTS.labels(endpoint="/api/facilities").inc()
    return jsonify(FACILITIES)

@app.get("/metrics")
def metrics():
    return Response(generate_latest(), mimetype=CONTENT_TYPE_LATEST)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
