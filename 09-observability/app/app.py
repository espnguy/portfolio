import time
import random
from flask import Flask, jsonify, request
from prometheus_client import Counter, Histogram, Gauge, generate_latest, CONTENT_TYPE_LATEST

app = Flask(__name__)

# Metrics
REQUEST_COUNT = Counter(
    "http_requests_total",
    "Total HTTP requests",
    ["method", "endpoint", "status_code"],
)
REQUEST_LATENCY = Histogram(
    "http_request_duration_seconds",
    "HTTP request latency",
    ["endpoint"],
    buckets=[0.01, 0.05, 0.1, 0.25, 0.5, 1.0, 2.5],
)
ACTIVE_USERS = Gauge("active_users", "Simulated active user count")
ERROR_RATE = Counter("http_errors_total", "Total HTTP errors", ["endpoint"])


@app.before_request
def start_timer():
    request._start_time = time.time()


@app.after_request
def record_metrics(response):
    latency = time.time() - request._start_time
    REQUEST_COUNT.labels(
        method=request.method,
        endpoint=request.path,
        status_code=response.status_code,
    ).inc()
    REQUEST_LATENCY.labels(endpoint=request.path).observe(latency)
    return response


@app.route("/metrics")
def metrics():
    return generate_latest(), 200, {"Content-Type": CONTENT_TYPE_LATEST}


@app.route("/health")
def health():
    return jsonify({"status": "ok"})


@app.route("/api/orders")
def orders():
    ACTIVE_USERS.set(random.randint(10, 500))
    time.sleep(random.uniform(0.01, 0.2))
    return jsonify({"orders": random.randint(100, 10000)})


@app.route("/api/error")
def simulate_error():
    ERROR_RATE.labels(endpoint="/api/error").inc()
    return jsonify({"error": "simulated error"}), 500


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
