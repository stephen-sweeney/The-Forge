# Governance Split — Policy Management vs. Policy Enforcement

**The Forge — Governed AI Infrastructure Platform**

The central architectural decision: where governance lives, and who can change it.

---

## The Problem

Moving inference inside K3s on worker-06 enables the full MLOps story.
But it creates a governance question that cannot be ignored.

Agency Paradox criterion 01 — separation of governance — holds that the
governance layer is structurally independent of the agent it governs, and
the agent cannot modify or bypass it. Physical separation on the M4 Pro is
the strongest form of that argument.

Move governance inside K3s and that argument weakens. A workload operating
inside the cluster operates on the same infrastructure tier as the layer
governing it. Kubernetes itself has the authority to modify, restart, or
redeploy any workload including governance.

**The question:** can the MLOps story and the governance story both be true
at the same time?

---

## The Resolution

Governance is split into two layers with different infrastructure homes.

### Policy Management — Inside the Cluster (worker-02)

The rules, risk thresholds, escalation criteria, and policy versioning are
platform services. They are managed via GitOps, deployed through ArgoCD,
stored in Harbor, and fully observable through the telemetry node. Governance
policy gets the same operational treatment as any other critical platform
service: versioned, tested, promoted, monitored, and alertable.

### Policy Enforcement — M4 Pro (Tier II, physically separate)

The pre-commit gate that evaluates each proposed action and issues a verdict
runs on Tier II hardware the cluster cannot reach as a workload. The cluster
pushes updated policy to the enforcement layer. The enforcement layer applies
it. An agent operating inside K3s cannot modify the enforcement process
because that process runs on a separate machine.

---

## Why This Pattern Matters

This is the production-viable pattern for governed AI systems at any scale.

An enterprise deploying governed AI cannot rely on physical separation
indefinitely — at scale, every enforcement boundary will be a logical
boundary. But the pattern of separating policy management (operationally
managed, platform-deployed, GitOps-controlled) from policy enforcement
(structurally isolated, independently operated) is the right architecture
at any scale.

The pattern is used in:
- **Hardware security modules** — policy managed in software, signing in hardware
- **Kubernetes admission webhooks** — policy declared as resources, enforced at the API boundary
- **Network access control** — policy configured centrally, enforced at the edge

---

## Naming

- **ClawLaw** — the specific pre-commit governance gate implementation
- **Vigil** — the desktop agent jurisdiction (a named composition of AgentVector laws)
- **SwiftVector** — the enforcement kernel (Swift implementation of AgentVector protocols)

ClawLaw is the gate. Vigil is the jurisdiction that defines what the gate enforces.
SwiftVector is the kernel that makes the gate fast. All three are real, distinct things.

---

## Full ADR

See [`docs/decisions/0006-governance-split.md`](../decisions/0006-governance-split.md) for the
complete decision record with options considered, rationale, and consequences.

---

## Related Documents

- [`cluster-overview.md`](cluster-overview.md) — node roles and topology
- [`mlops-architecture.md`](mlops-architecture.md) — the model lifecycle end to end
- [`../governance/where-kyverno-ends.md`](../governance/where-kyverno-ends.md) — positioning against policy engines
- [`../governance/action-lifecycle.md`](../governance/action-lifecycle.md) — propose → evaluate → record
