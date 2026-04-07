# Service Boundaries

**Status:** Draft
**The Forge — Governed AI Infrastructure Platform**

Platform services, workloads, observability, and governance service boundaries.

---

## Purpose

This document defines the service boundary model for The Forge: which services
run on which nodes, how they communicate, and what isolation guarantees exist
between platform infrastructure, application workloads, observability, and
governance services.

The node specialization model (each worker has a specific operational role)
is the physical enforcement of these boundaries. See
[`cluster-overview.md`](cluster-overview.md) for node assignments.

---

## Service Categories

| Category | Nodes | Services |
|---|---|---|
| **Platform** | ctrl-01, worker-03 | K3s API, ArgoCD, GitHub Actions runner |
| **Workloads** | worker-01, worker-02 | Harbor, Vault, Nginx ingress, ClawLaw proxy |
| **Data** | worker-04 | PostgreSQL, MinIO |
| **Observability** | worker-05 | Prometheus, Grafana, Loki, Alertmanager |
| **Governance** | worker-02 (management), M4 Pro (enforcement) | Policy management, enforcement gate |

---

## Content

*Detailed service communication matrix, port assignments, and RBAC boundaries
to be documented during Phase 1.*

---

## Related Documents

- [`cluster-overview.md`](cluster-overview.md) — node roles
- [`network-topology.md`](network-topology.md) — physical and logical networking
- [`governance-split.md`](governance-split.md) — governance service split
