# ADR-0006: Governance Split — Policy Management Inside the Cluster, Enforcement at the Physical Boundary

**Status:** Accepted  
**Date:** 2026  
**Context:** The Forge · Governed AI Infrastructure Platform

---

## Context

The Forge is a three-tier governed AI platform. Tier I is a six-node Intel K3s
cluster. Tier II is an M4 Pro Mac Mini running the ClawLaw pre-commit governance
gate. Tier III is a Mac Studio serving as the high-capacity inference substrate.

A seventh node — an older Mac Studio repurposed as an Apple Silicon K3s worker —
is proposed for Tier I. Its role is to bring inference inside the cluster as a
schedulable Kubernetes workload, completing the MLOps pipeline end to end.

This proposal introduces a governance architecture question that cannot be deferred.

---

## The Problem

Inference running inside K3s creates a tension between two things the platform
is trying to demonstrate simultaneously.

**The MLOps story requires inference inside the cluster.**

Without an Apple Silicon node inside K3s, inference never becomes a Kubernetes
workload. ArgoCD can deploy model artifacts to Harbor. The delivery pipeline can
version them. The telemetry node can observe the cluster. But the inference serving
step runs on external hardware outside the GitOps lifecycle.

The model is never *promoted through the cluster*. Training, evaluation, and
registry management are platform-managed — but inference serving is not.
The MLOps pipeline breaks at its most critical transition. The claim that
The Forge runs the full model lifecycle cannot be made honestly until inference
is a schedulable cluster workload.

**The governance story requires separation.**

Agency Paradox criterion 01 — separation of governance — holds that the governance
layer is structurally independent of the agent it governs, and the agent cannot
modify or bypass it.

Physical separation on the M4 Pro is the strongest form of this argument.
An agent operating on worker-06 inside K3s operates on a different machine, a
different OS, and a different network boundary than the governance process
evaluating its actions.

Move governance inside K3s and that argument weakens. Kubernetes itself — the
kubelet, ArgoCD, the API server — has the authority to modify, restart, or
redeploy any workload including governance. A compromised cluster compromises
governance simultaneously. The governance layer becomes a peer workload, not a
structural boundary.

**The question:** can both stories be true at the same time?

---

## Options Considered

### Option A: Keep governance on M4 Pro, accept the MLOps gap

Leave ClawLaw entirely on Tier II. Inference on worker-06 routes out of the
cluster to the M4 Pro gate before execution.

**Keeps:** Criterion 01 fully intact. Physical separation is unambiguous.

**Costs:** A network hop between the cluster and the M4 Pro for every governed
inference action. Architectural complexity: the cluster calls an external service
to evaluate its own workloads. The MLOps pipeline cannot close inside the cluster.
Inference is never a first-class cluster workload with GitOps deployment semantics.

### Option B: Move governance entirely inside K3s

Deploy ClawLaw as a cluster service on worker-02 or a dedicated node.
Governance is now fully platform-managed.

**Gets:** Operational benefits: GitOps-managed policy deployment, full observability
via the telemetry node, Kubernetes RBAC controlling policy modification,
Harbor-versioned policy artifacts. Governance itself becomes governed infrastructure.
The MLOps story closes.

**Costs:** Criterion 01 weakens materially. An agent operating inside K3s operates
on the same infrastructure tier as its governance layer. The cluster admin can
redeploy the governance service the same way it redeploys any other manifest.
Physical separation is lost. The blast radius of a cluster compromise now includes
governance.

### Option C: Split governance into two layers with different infrastructure homes

Separate policy management from policy enforcement.

**Policy management runs inside the cluster.**
The rules, risk thresholds, escalation criteria, and policy versioning are
platform services deployed on worker-02. Managed via GitOps, deployed through
ArgoCD, stored in Harbor, observable through Prometheus and Loki on worker-05.
The governance proxy on worker-02 handles policy distribution, request routing,
and enforcement coordination.

**Policy enforcement stays on the M4 Pro.**
The pre-commit gate that evaluates each proposed action and issues a verdict
runs on Tier II hardware the cluster cannot reach as a workload. Updated policy
is pushed to the enforcement layer by the cluster. The enforcement layer applies it.
An agent operating inside K3s cannot modify the enforcement process because that
process runs on a separate machine.

---

## Decision

**Option C is accepted.**

---

## Rationale

### Criterion 01 holds where it matters

Criterion 01 concerns the *enforcement boundary*, not the policy management
layer. An agent cannot alter its governance by modifying policy management
infrastructure — because the policies do not become verdicts until they reach
the enforcement layer on the M4 Pro, which the agent cannot reach.

Policy management inside the cluster is equivalent to policy declaration in
Kyverno: the rules live inside Kubernetes, but the enforcement webhook intercepts
requests at a structural boundary before execution. Nobody argues that Kyverno
violates separation of governance because its policies are stored as Kubernetes
resources. The separation is at enforcement, not at declaration.

### Operations are stronger, not weaker

Governance policy managed through GitOps means policy changes are reviewed,
versioned, tested in dry-run, and promoted through the same pipeline as
application configuration. Ad hoc modification of governance policy becomes
structurally harder, not easier. The audit trail for policy changes is the
same as the audit trail for infrastructure changes: the Git commit log.

Governance policy observable through Prometheus and Loki means you can alert
on policy drift, monitor enforcement latency, and investigate governance
anomalies with the same tools used to investigate any other platform issue.
Governance that is unobservable is governance that cannot be improved.

### This is the production-viable pattern

In production AI systems at scale, governance cannot run on dedicated external
hardware indefinitely. The pattern that scales is policy-as-platform-service
with enforcement at a structural boundary. This is the architecture used in
hardware security modules (policy managed in software, signing in hardware),
in Kubernetes admission webhooks (policy declared as resources, enforced at
the API boundary), and in network access control systems (policy configured
centrally, enforced at the edge).

The Forge implements the same pattern. The cluster manages what is governed.
The M4 Pro enforces it. The pattern transfers to any deployment context.

### The MLOps story closes

With Option C, inference on worker-06 is a fully governed, fully schedulable
Kubernetes workload. The model lifecycle runs inside a single operational
environment. Training, evaluation, registry promotion, inference deployment,
observability, governance, and evidence capture are all platform-managed.

That is the claim The Forge is built to demonstrate.

---

## Consequences

### New components required

**ClawLaw governance proxy (worker-02):** A new cluster service responsible
for policy management, policy distribution to the Tier II enforcement layer,
request routing, and enforcement coordination. This is the component that
makes governance a platform service.

**Policy distribution channel:** A defined protocol by which the cluster
pushes updated policy to the M4 Pro enforcement layer. The enforcement layer
pulls on a cadence or receives push notifications on policy update events.
This channel must be authenticated and the policy payload must be signed —
the enforcement layer should not apply policy it cannot verify came from
an authorised source.

**Governance observability extension:** worker-05 telemetry stack extended
to capture governance proxy metrics (policy update events, routing latency,
enforcement response times) alongside infrastructure and inference metrics.

### Existing components unchanged

The ClawLaw enforcement kernel on the M4 Pro is unchanged. It continues
to evaluate proposed actions and issue verdicts. It now receives policy
from the cluster governance proxy rather than managing it locally.

The three decision states — ALLOW, DENY, ESCALATE — are unchanged.

The evidence schema is unchanged. The audit record captures the enforcement
verdict, the policy version that produced it, and the full action context.

### The ADR that should be written next

`docs/governance/governance-split.md` — a full technical specification of
the policy distribution protocol, the authentication model, the failure modes,
and the fallback behavior when the cluster governance proxy is unavailable.

The critical failure mode to specify: if the governance proxy on worker-02
is unavailable, the enforcement layer on the M4 Pro must fall back to a
safe default. The options are fail-closed (deny all actions until policy
is restored), apply the last known good policy, or escalate all actions
to human review. The fail-closed default is consistent with the broader
ClawLaw architecture and should be the documented behaviour.

---

## The Broader Argument

This decision is worth publishing as a position paper because it addresses
a question that will arise for any serious AI governance deployment:

*Where does the governance layer live, and who can change it?*

The answer — policy management as a platform service, enforcement at a
structural boundary, with a verified distribution channel between them —
is not specific to The Forge. It is the architecture that makes governed
AI systems operationally sustainable at scale while preserving the
structural independence that governance requires to mean anything.

The Forge makes that architecture observable and demonstrable.
That is the position paper.

---

*See also:*  
`docs/governance/where-kyverno-ends.md`  
`docs/architecture/governance-split.md`  
`docs/architecture/mlops-architecture.md`
