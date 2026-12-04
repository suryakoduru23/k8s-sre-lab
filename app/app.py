"""Simple Flask service used to practise Kubernetes + SRE concepts.

Endpoints
  /          - returns a greeting (message comes from a ConfigMap env var)
  /healthz   - liveness probe
  /readyz    - readiness probe
  /metrics   - Prometheus metrics (request count + latency histogram)
  /fail      - returns HTTP 500, used to test error-rate SLO alerts
"""
import os
import time

from flask import Flask, Response, g, jsonify, request
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest

app = Flask(__name__)

APP_MESSAGE = os.getenv("APP_MESSAGE", "Hello from k8s-sre-lab")
APP_VERSION = os.getenv("APP_VERSION", "1.0.0")

REQUESTS = Counter(
    "http_requests_total", "Total HTTP requests", ["method", "path", "status"]
)
LATENCY = Histogram(
    "http_request_duration_seconds", "Request latency in seconds", ["path"]
)


@app.before_request
def start_timer():
    g.start = time.perf_counter()


@app.after_request
def record_metrics(response):
    if request.path != "/metrics":
        LATENCY.labels(request.path).observe(time.perf_counter() - g.start)
        REQUESTS.labels(request.method, request.path, response.status_code).inc()
    return response


@app.route("/")
def index():
    return jsonify(
        message=APP_MESSAGE,
        version=APP_VERSION,
        pod=os.getenv("HOSTNAME", "local"),
    )


@app.route("/healthz")
def healthz():
    return jsonify(status="ok")


@app.route("/readyz")
def readyz():
    return jsonify(status="ready")


@app.route("/fail")
def fail():
    return jsonify(error="simulated failure"), 500


@app.route("/metrics")
def metrics():
    return Response(generate_latest(), mimetype=CONTENT_TYPE_LATEST)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.getenv("PORT", "8080")))
