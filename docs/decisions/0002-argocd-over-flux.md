# ADR-0002: ArgoCD Over Flux

**Status:** Accepted
**Date:** 2026
**Context:** The Forge · Governed AI Infrastructure Platform

---

## Context

The Forge requires a GitOps operator to manage cluster state declaratively.
The two leading options are ArgoCD and Flux.

---

## Decision

ArgoCD is adopted as the GitOps operator for The Forge.

---

## Rationale

- **Industry dominance** — ArgoCD is the more widely adopted choice in enterprise
  environments. Hiring managers expect ArgoCD fluency.
- **UI and observability** — ArgoCD provides a web UI for deployment status,
  sync state, and drift detection. This is valuable for the governance dashboard
  integration and for demonstrating operational awareness.
- **ApplicationSet** — ArgoCD's ApplicationSet controller supports multi-cluster
  management, which is required for the Phase 4 cloud bridge.
- **Ecosystem integration** — ArgoCD integrates cleanly with Harbor, Kyverno
  dry-run validation, and GitHub Actions pipelines.

Flux is lighter and pull-based, preferred in some cloud-native shops. It was
not chosen because ArgoCD's UI and multi-cluster features outweigh Flux's
operational simplicity for this use case.

---

## Consequences

- All cluster state is managed through ArgoCD Application manifests
- Deployment promotion follows the GitOps pattern: commit → sync → deploy
- The ArgoCD web UI provides operational visibility into sync state
- Multi-cluster management via ApplicationSet is available for Phase 4

---

*See also:*
[`docs/architecture/mlops-architecture.md`](../architecture/mlops-architecture.md) — the delivery pipeline
