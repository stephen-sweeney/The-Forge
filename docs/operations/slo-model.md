# SLO Model

**The Forge — Governed AI Infrastructure Platform**

What is measured, what pages, and the error budget.

---

## Platform Service SLOs

### Governance Demo Service

| SLO | Target | Window | Tool |
|---|---|---|---|
| Availability | 99.5% | Rolling 7-day | Prometheus · Grafana |
| Latency (policy evaluation) | p95 < 500ms | Rolling 7-day | Prometheus · Grafana |
| Latency (governance gate) | Median < 5ms, P95 < 10ms | Rolling 7-day | Prometheus |
| Error budget | 0.5% = 50.4 min/week | Rolling 7-day | Grafana dashboard |

### ClawLaw Enforcement Layer (Tier II)

| Metric | Measured | Baseline |
|---|---|---|
| Gate latency (median) | 3.2ms | Benchmark: 200 consecutive legitimate actions |
| Gate latency (P95) | 8.1ms | |
| Gate latency (P99) | 14.7ms | |
| False positive rate | 0% | 200 consecutive legitimate dev actions |

### Cluster Infrastructure

| SLO | Target | Window |
|---|---|---|
| Node availability | 100% (all 6 nodes) | Rolling 30-day |
| etcd leader stability | Zero unexpected elections | Rolling 30-day |
| Certificate rotation | Automatic, zero-downtime | Per rotation event |

The 30-day cluster validation established baseline: 100% uptime across all
six nodes, zero unexpected etcd leader elections, automatic certificate
rotation on day 22.

---

## Error Budget Policy

When the error budget is burned:
1. No new feature deployments until budget recovers
2. All engineering effort redirects to reliability
3. Postmortem required for any event that burns >10% of budget

Error budget tracked in Grafana as a time-series dashboard with
burn rate alerts in Alertmanager.

---

## What Deserves a Page

| Signal | Action | Rationale |
|---|---|---|
| Governance gate latency > 50ms sustained | Page | Governance overhead is invisible at <10ms; 50ms means something is wrong |
| Service availability below SLO for >5 min | Page | SLO breach in progress |
| etcd leader election | Page | Control plane instability |
| Error budget burn rate > 2x normal | Warning | Will breach SLO if trend continues |
| Certificate expiration < 7 days | Warning | Should auto-rotate; if not, investigate |
| Node unreachable for > 2 min | Page | Possible hardware failure |

---

## Related Documents

- [`observability.md`](observability.md) — the full ISR-to-observability stack
- [`incident-log.md`](incident-log.md) — live operational record
- [`../governance/evidence-schema.md`](../governance/evidence-schema.md) — per-action audit records
