# ADR-0003: Kyverno Before Custom Governance

**Status:** Accepted
**Date:** 2026
**Context:** The Forge · Governed AI Infrastructure Platform

---

## Context

The Forge has two governance layers: Kubernetes-native structural policy
(admission control) and the ClawLaw intent-aware governance gate. The question
is sequencing: which comes first?

---

## Decision

Install and operate Kyverno (structural Kubernetes policy) before building
or deploying custom governance (ClawLaw/Vigil).

---

## Rationale

- **Table stakes first** — Kyverno is what every production Kubernetes cluster
  runs. Operating it competently is a prerequisite for credibility, not a
  differentiator.
- **Foundation for comparison** — the position paper "Where Kyverno Ends and
  Governed Autonomy Begins" requires operating experience with Kyverno to be
  credible. You must know what it does well before explaining what it cannot do.
- **Operational discipline** — Kyverno policies enforce resource constraints,
  naming conventions, and label requirements from day one. This prevents
  configuration drift during the build phase.
- **Complementary, not competing** — Kyverno governs the Kubernetes control
  plane. ClawLaw governs the inference boundary. Both are necessary. Building
  Kyverno first establishes the structural layer that ClawLaw extends.

---

## Consequences

- Kyverno is deployed in Phase 1 with at least three enforced policies
- ClawLaw governance proxy is deployed in Phase 3
- The "Where Kyverno Ends" paper is written with real operational experience
- The distinction between structural and intent-aware governance is demonstrable

---

*See also:*
[`docs/governance/where-kyverno-ends.md`](../governance/where-kyverno-ends.md)
