# ADR-0007: MLOps on Kubernetes Primitives

**Status:** Accepted
**Date:** 2026
**Context:** The Forge · Governed AI Infrastructure Platform

---

## Context

The Forge requires an MLOps infrastructure for the model lifecycle: training
jobs, model registry, inference serving, drift detection. The options are
managed MLOps platforms (MLflow, Kubeflow, SageMaker) or Kubernetes-native
primitives (K8s Jobs, Harbor, ArgoCD, Prometheus).

---

## Decision

Build the MLOps lifecycle on Kubernetes primitives rather than adopting a
managed MLOps platform.

---

## Rationale

- **Governance integration** — the governance layer must intercept every stage
  of the model lifecycle. Managed platforms abstract away the control points
  where governance evaluation must occur. Kubernetes primitives expose them.
- **Platform engineering demonstration** — the purpose of The Forge is to
  demonstrate platform engineering capability. Using K8s Jobs, Harbor, and
  ArgoCD for the model lifecycle demonstrates deeper Kubernetes fluency than
  deploying a managed platform.
- **Observability alignment** — Kubernetes-native workloads produce metrics,
  logs, and traces through the same observability stack as infrastructure.
  Managed platforms often have their own observability that doesn't integrate
  cleanly.
- **Operational simplicity** — Kubeflow is complex. MLflow requires a tracking
  server. For the scale of The Forge (single models, constrained training runs),
  K8s Jobs with a governed wrapper are sufficient and fully observable.

---

## Consequences

- Training runs are K8s Jobs managed by ArgoCD
- Model artifacts are stored in Harbor alongside container images
- Model promotion follows the same GitOps pattern as service deployment
- The governance layer wraps training jobs (budget enforcement, anomaly detection)
- No additional MLOps platform to install or operate

---

*See also:*
[`docs/architecture/mlops-architecture.md`](../architecture/mlops-architecture.md) — the full MLOps lifecycle
