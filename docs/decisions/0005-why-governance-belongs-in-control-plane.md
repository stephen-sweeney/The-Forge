# ADR-0005: Why Governance Belongs in the Control Plane

**Status:** Accepted
**Date:** 2026
**Context:** The Forge · Governed AI Infrastructure Platform

---

## Context

The governance architecture must be positioned relative to the Kubernetes
control plane. The question: should governance be a sidecar, a workload,
or a control plane concern?

---

## Decision

Governance is a control plane concern, not a workload sidecar.

---

## Rationale

- **Structural independence** — Agency Paradox criterion 01 requires that
  governance is structurally independent of the workloads it governs. A
  sidecar runs in the same pod as the workload. A workload runs on the same
  node. Only a control plane position (or physical separation) provides
  the independence the criterion requires.
- **Platform-level visibility** — governance decisions affect the entire
  platform, not a single workload. They require platform-level observability,
  platform-level policy management, and platform-level audit trails.
- **Operational maturity** — governance managed as a platform service gets
  GitOps deployment, versioned policy, automated testing, and the same
  operational rigor as any other critical infrastructure component.

This ADR led directly to ADR-0006 (Governance Split), which refined the
position: policy *management* belongs in the control plane, policy
*enforcement* belongs at a structural boundary.

---

## Consequences

- Governance policy is managed as a platform service on worker-02
- Governance enforcement runs on Tier II (M4 Pro), physically separate
- The governance split architecture (ADR-0006) implements this decision

---

*See also:*
[`docs/decisions/0006-governance-split.md`](0006-governance-split.md) — the implementation decision
[`docs/architecture/governance-split.md`](../architecture/governance-split.md) — architectural documentation
