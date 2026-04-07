# ADR-0004: Observability Before Automation

**Status:** Accepted
**Date:** 2026
**Context:** The Forge · Governed AI Infrastructure Platform

---

## Context

The Forge build sequence must prioritize either observability infrastructure
(Prometheus, Grafana, Loki, Alertmanager) or automation infrastructure
(CI/CD pipelines, automated deployment promotion).

---

## Decision

Deploy the full observability stack before building CI/CD automation.

---

## Rationale

The ISR sequencing argument: you must be able to see the terrain before
you automate movement across it.

- **Intelligence (traces)** — you need to reconstruct what happened before
  you automate what will happen
- **Surveillance (metrics)** — you need continuous measurement before you
  can define SLOs that automation must respect
- **Reconnaissance (logs)** — you need investigation capability before
  automation introduces failure modes you haven't seen yet

Automating deployments without observability means you cannot detect when
automation causes degradation. The alerting philosophy — what deserves a page
vs. a warning vs. silence — must be established before automated deployments
can trigger those alerts.

---

## Consequences

- Observability stack (kube-prometheus-stack, Loki) deploys in Phase 1
- CI/CD pipelines (GitHub Actions → ArgoCD) deploy in Phase 2
- SLOs are defined with real baseline data from Phase 1 observability
- Automation is observable from its first deployment

---

*See also:*
[`docs/operations/observability.md`](../operations/observability.md) — the ISR-to-observability contract
