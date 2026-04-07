# Observability

**The Forge — Governed AI Infrastructure Platform**

The full observability stack and the ISR-to-observability contract.

---

## The ISR Framework

The Forge applies the ISR (Intelligence, Surveillance, Reconnaissance) intelligence
framework to observability. This mapping is structural, not metaphorical.

| ISR Function | Observability Equivalent | MLOps Application | Tool |
|---|---|---|---|
| **Intelligence** — reconstruct what happened | **Traces** — distributed request reconstruction | Inference provenance · session reconstruction | Tempo · OpenTelemetry |
| **Surveillance** — continuous monitoring of known indicators | **Metrics** — time-series measurement of defined signals | Token throughput · latency · governance evaluation time · drift scores | Prometheus · Grafana |
| **Reconnaissance** — active investigation of unknown territory | **Logs** — raw event records for open-ended investigation | Session logs · governance decisions · behavioral anomaly investigation | Loki |

Each data type answers a different operational question. Conflating them
produces dashboards that look impressive and tell you nothing under pressure.

---

## The Operational Analogy

> "If you're shooting, you're losing." — 19D Cavalry Scout doctrine.

Applied to platform engineering: if your system is generating incidents, your
observability has already failed. The goal is to see the degradation before the
customer does — to hold the terrain before you need to fight for it.

- **Intelligence** answers: *what happened?* After-the-fact reconstruction.
  Traces show the path a request took through the system.
- **Surveillance** answers: *is the known-good state holding?* Continuous
  measurement against declared thresholds. Metrics tell you when a signal
  deviates from baseline.
- **Reconnaissance** answers: *what is happening in territory we haven't mapped?*
  Open-ended investigation. Logs are the raw event record for questions you
  haven't thought to ask yet.

---

## The Stack

### Deployed on worker-05 (Telemetry and Audit)

| Component | Role | Source |
|---|---|---|
| **Prometheus** | Metrics collection | kube-prometheus-stack Helm chart |
| **Grafana** | Dashboards and visualization | kube-prometheus-stack |
| **Alertmanager** | Alert routing and silencing | kube-prometheus-stack |
| **Loki** | Log aggregation | Standalone Helm chart |
| **Tempo** | Distributed tracing (Phase 2) | Standalone Helm chart |
| **OpenTelemetry** | Instrumentation standard (Phase 2) | Collector DaemonSet |

worker-05 is the dedicated observability node. Isolation is deliberate: when a
workload on another node is misbehaving, the telemetry node needs to be functional.

### Alerting Philosophy

Alerts are routed to PagerDuty (or ntfy for self-hosted). This means alerts
actually page you on your phone. Not theater — real operational experience.

Three tiers:
- **Page** — service degradation that will breach SLO if unaddressed. Wakes you up.
- **Warning** — anomaly that warrants investigation during working hours.
- **Info** — logged, dashboarded, not routed to a human.

The contract: every alert that pages must have a documented runbook response.
If you can't write the runbook, the alert is not ready to page.

---

## Governance Observability

The governance layer produces its own signals:

- **Metrics:** governance evaluation time, verdict distribution (ALLOW/DENY/ESCALATE),
  policy version in use, escalation queue depth
- **Logs:** per-action decision records, policy match details, escalation outcomes
- **Traces:** end-to-end provenance from prompt to execution to evidence record

These signals flow to the same observability stack on worker-05, providing
unified dashboards for both infrastructure health and governance health.

---

## Related Documents

- [`slo-model.md`](slo-model.md) — what is measured, what pages, error budget
- [`incident-log.md`](incident-log.md) — live operational record
- [`../architecture/cluster-overview.md`](../architecture/cluster-overview.md) — node roles
- [`../architecture/mlops-architecture.md`](../architecture/mlops-architecture.md) — MLOps signal types
