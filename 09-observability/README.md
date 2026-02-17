# Observability Stack — Prometheus + Grafana

Full observability stack for a Flask microservice using Prometheus for metrics collection, Grafana for visualization, and alerting rules tied to SLO thresholds. Mirrors the observability patterns used in production at Global Payments.

## Stack

| Component | Purpose | Port |
|-----------|---------|------|
| Flask App | Instrumented service exposing `/metrics` | 5000 |
| Prometheus | Metrics scraping + alerting rules evaluation | 9090 |
| Grafana | Dashboard visualization + alert routing | 3000 |

## Instrumented Metrics

| Metric | Type | Description |
|--------|------|-------------|
| `http_requests_total` | Counter | Total requests by method, endpoint, status |
| `http_request_duration_seconds` | Histogram | Latency distribution (P50/P95/P99) |
| `active_users` | Gauge | Simulated concurrent user count |
| `http_errors_total` | Counter | Total error responses by endpoint |

## Alert Rules

| Alert | Threshold | Severity |
|-------|-----------|---------|
| `HighErrorRate` | error rate > 10% for 2m | warning |
| `SlowResponseTime` | P95 latency > 1.0s for 5m | warning |
| `AppDown` | target unreachable for 1m | critical |
| `HighRequestVolume` | rate > 100 req/s for 2m | info |

The `SlowResponseTime` alert maps directly to an SLO: P95 latency ≤ 1.0s. Alerting fires before the SLO window is exhausted, giving time to remediate.

## Project Structure

```
09-observability/
├── docker-compose.yml
├── app/
│   ├── app.py                        # Flask app with prometheus_client instrumentation
│   ├── requirements.txt
│   └── Dockerfile
├── prometheus/
│   ├── prometheus.yml                # Scrape config + alertmanager reference
│   └── alerts.yml                   # SLO-based alerting rules
└── grafana/
    ├── provisioning/
    │   ├── datasources/prometheus.yml
    │   └── dashboards/dashboards.yml
    └── dashboards/
        └── flask-app.json            # Pre-built SLO dashboard
```

## Usage

```bash
docker compose up -d

# Flask app with metrics
open http://localhost:5000/metrics

# Prometheus — query metrics, check alert state
open http://localhost:9090
# Example queries:
#   rate(http_requests_total[1m])
#   histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))

# Grafana — pre-built SLO dashboard
open http://localhost:3000
# Login: admin / admin

# Generate some traffic
for i in {1..50}; do curl -s http://localhost:5000/api/orders > /dev/null; done
for i in {1..5}; do curl -s http://localhost:5000/api/error > /dev/null; done

# Reload Prometheus config without restart
curl -X POST http://localhost:9090/-/reload

docker compose down -v
```
