# The Forge

**Governed AI Infrastructure Platform**

A six-node Kubernetes cluster — the operational substrate where
the AgentVector governance architecture runs against real workloads.

---

## Why This Exists

Vigil and WatchStation needed a serious operational home. A single machine
running Docker is not an operational environment. A governed AI system
requires real infrastructure: multi-node resilience, GitOps deployment,
continuous observability, CI/CD pipelines, and runbook-governed procedures.

So I built The Forge — a six-node Kubernetes cluster running on Intel Mac Minis.
The hardware choice is deliberate: Mac Minis generate minimal heat and noise,
making a six-node cluster viable in a home environment where a server rack is not.
The thermal constraint that shaped the hardware decision is baked into the name.

Building it properly required developing platform engineering capabilities. That
is a secondary outcome of building something real, not the primary purpose.

The governing principle: **agents propose, platforms enforce.**

> "If you're shooting, you're losing." — 19D Cavalry Scout doctrine.
> The map should prevent the conflict, not react to it.
> In platform terms: your observability should see the degradation
> before the customer does.

---

## What Runs Here

**The Forge is the infrastructure. These are the workloads:**

**Vigil** — the desktop agent governance jurisdiction of the AgentVector framework.
Vigil composes the framework's abstract laws (Boundary, Resource, Authority) into
concrete desktop agent constraints: token budgets, filesystem boundaries, network
scope, approval queues.

**WatchStation** — the reference application built on Vigil. Governance dashboard
for desktop agents — enforcement, observability, approval queue, knowledge substrate.
Built on the M4 Pro Mac Mini as the primary edge node; The Forge provides the
supporting platform infrastructure.

The cluster exists to give these systems a production-grade operational environment,
not a laptop running a single Docker container.

---

## The Hardware

**Six Intel Mac Mini nodes** — 3 control plane, 3 worker
Running Linux (K3s). Intel, not Apple Silicon. The Darwin heritage
is in the practitioner, not the nodes.

**M4 Pro Mac Mini** — primary edge node
macOS. Apple Silicon. Runs Vigil enforcement kernel (SwiftVector),
WatchStation, and local model inference (Ollama / MLX). This is where
governed AI on Apple Silicon is an operational reality.

---

## The Stack

**Cluster substrate:** K3s
**GitOps operator:** ArgoCD
**Observability:** Prometheus · Grafana · Loki · Alertmanager · OpenTelemetry
**Policy enforcement:** Kyverno
**CI/CD:** GitHub Actions → GHCR → ArgoCD sync
**Secrets management:** cert-manager · external-secrets operator
**Backup:** Velero → cloud object storage

---

## The Observability Model

The Forge uses an ISR framework to reason about observability data:

| ISR Function | Observability Equivalent | Tool |
|---|---|---|
| **Intelligence** — reconstruct what happened | **Traces** — distributed request reconstruction | OpenTelemetry / Tempo |
| **Surveillance** — continuous monitoring of known indicators | **Metrics** — time-series measurement of defined signals | Prometheus / Grafana |
| **Reconnaissance** — active investigation of unknown territory | **Logs** — raw event records for open-ended investigation | Loki |

Each data type answers a different operational question. Conflating them
produces dashboards that look impressive and tell you nothing under pressure.

Full observability contract: [`docs/operations/observability.md`](docs/operations/observability.md)

---

## The Governance Layer

Kubernetes policy engines (Kyverno, OPA/Gatekeeper) enforce structural rules:
does this resource conform to declared constraints? They do not evaluate intent.

The Vigil governance layer — running on the M4 Pro, deployed through The Forge —
addresses what admission control cannot:

- **Intent evaluation** — why is this action being proposed?
- **Composition tracking** — do individually valid actions collectively constitute scope creep?
- **Probabilistic risk scoring** — what is the risk class of this action given context?
- **Human-in-the-loop escalation** — when should a human principal approve before execution?
- **Evidence capture** — full provenance chain from prompt to execution to audit record

The action lifecycle: **Propose → Evaluate → Allow / Deny / Escalate → Record**

See [`docs/governance/action-lifecycle.md`](docs/governance/action-lifecycle.md)
See [`docs/governance/where-kyverno-ends.md`](docs/governance/where-kyverno-ends.md)

---

## Where This Is Going

**Phase 1 — Foundation (in progress)**
- [ ] Cluster up and GitOps managed by ArgoCD
- [ ] Full observability stack deployed and dashboards live
- [ ] Kyverno policies enforced and documented
- [ ] Real alerting routing to on-call (Alertmanager → PagerDuty)
- [ ] Cloud backup target connected (Velero → S3)
- [ ] First three ADRs written
- [ ] SLOs defined for platform services

**Phase 2 — Platform Maturity**
- [ ] GitHub Actions CI/CD pipeline: build → GHCR → ArgoCD sync
- [ ] PR validation pipeline: helm lint → Kyverno dry-run → policy check
- [ ] Multi-cluster: EKS or GKE cluster federated via ArgoCD ApplicationSet
- [ ] Failure drills documented with postmortem notes
- [ ] CKA certification

**Phase 3 — Governance Integration**
- [ ] Vigil / WatchStation deployed as cluster workload
- [ ] Governed action demo: Allow / Deny / Escalate scenarios
- [ ] Evidence schema implemented and populated
- [ ] Human-in-the-loop approval flow working
- [ ] Position paper: "Where Kyverno Ends and Governed Autonomy Begins"

---

## Documentation

### Architecture
- [`docs/architecture/cluster-overview.md`](docs/architecture/cluster-overview.md) — node roles, hardware rationale, topology
- [`docs/architecture/network-topology.md`](docs/architecture/network-topology.md) — switching, ingress, service exposure, trust boundaries
- [`docs/architecture/governance-control-plane.md`](docs/architecture/governance-control-plane.md) — the governed action model
- [`docs/architecture/service-boundaries.md`](docs/architecture/service-boundaries.md) — platform, workloads, observability services

### Operations
- [`docs/operations/bootstrap.md`](docs/operations/bootstrap.md) — cluster bring-up procedure
- [`docs/operations/observability.md`](docs/operations/observability.md) — the full stack and the contract
- [`docs/operations/upgrades.md`](docs/operations/upgrades.md) — preflight, rollout order, rollback
- [`docs/operations/node-replacement.md`](docs/operations/node-replacement.md) — drain, reprovision, rejoin
- [`docs/operations/backup-recovery.md`](docs/operations/backup-recovery.md) — what is backed up, where, how to restore
- [`docs/operations/slo-model.md`](docs/operations/slo-model.md) — what is measured, what pages, error budget
- [`docs/operations/incident-log.md`](docs/operations/incident-log.md) — live operational record

### Governance
- [`docs/governance/action-lifecycle.md`](docs/governance/action-lifecycle.md) — propose → evaluate → record
- [`docs/governance/policy-model.md`](docs/governance/policy-model.md) — rules, risk classes, scope definitions
- [`docs/governance/evidence-schema.md`](docs/governance/evidence-schema.md) — what gets recorded per action
- [`docs/governance/escalation-rules.md`](docs/governance/escalation-rules.md) — when humans are required
- [`docs/governance/where-kyverno-ends.md`](docs/governance/where-kyverno-ends.md) — positioning vs. existing ecosystem

### Decisions (ADRs)
- [`docs/decisions/0001-why-mac-mini-cluster.md`](docs/decisions/0001-why-mac-mini-cluster.md)
- [`docs/decisions/0002-argocd-over-flux.md`](docs/decisions/0002-argocd-over-flux.md)
- [`docs/decisions/0003-kyverno-before-custom-governance.md`](docs/decisions/0003-kyverno-before-custom-governance.md)
- [`docs/decisions/0004-observability-before-automation.md`](docs/decisions/0004-observability-before-automation.md)
- [`docs/decisions/0005-why-governance-belongs-in-control-plane.md`](docs/decisions/0005-why-governance-belongs-in-control-plane.md)

### Demos
- [`docs/demos/governed-deployment.md`](docs/demos/governed-deployment.md) — allow scenario
- [`docs/demos/denied-action.md`](docs/demos/denied-action.md) — deny scenario with policy output
- [`docs/demos/escalated-action.md`](docs/demos/escalated-action.md) — human approval flow

---

## Repo Structure

```
the-forge/
├── README.md
├── docs/
│   ├── architecture/
│   ├── operations/
│   ├── governance/
│   ├── decisions/          ← ADRs
│   └── demos/
├── infrastructure/
│   ├── bootstrap/          ← node provisioning scripts
│   ├── cluster/            ← K3s configuration
│   ├── networking/         ← ingress, DNS, certificates
│   ├── storage/            ← PVCs, backup config
│   ├── observability/      ← kube-prometheus-stack, Loki
│   └── security/           ← Kyverno policies, RBAC
├── workloads/
│   ├── demo-apps/          ← synthetic workloads for testing
│   ├── platform-services/  ← internal tools
│   └── governance-demo/    ← Vigil / WatchStation deployment
├── scripts/
│   ├── bootstrap-node.sh
│   ├── health-check.sh
│   └── backup-verify.sh
├── artifacts/
│   ├── diagrams/
│   ├── screenshots/        ← live dashboard captures
│   └── demo-recordings/
└── roadmap.md
```

---

## Current Status

**Phase 1 — active**

Cluster is up. GitOps bootstrapping in progress. Observability stack deploying.
First ADRs being written. Cloud backup target connecting.

See [`roadmap.md`](roadmap.md) for the full phased plan.

---

## Author

Stephen Sweeney — thirty years on the Apple platform.
Linux infrastructure → iOS engineering → aviation software → AI governance infrastructure.

The career arc: [macsweeney.tech](https://macsweeney.tech)
The governance framework: [agentincommand.ai](https://agentincommand.ai)
The position paper: [The Agency Paradox](https://macsweeney.tech)
Contact: [stephen@agentincommand.ai](mailto:stephen@agentincommand.ai)

---

## Background

**Why Mac Minis?**
Six Intel Mac Minis running K3s on Linux. The rationale is in
[`docs/decisions/0001-why-mac-mini-cluster.md`](docs/decisions/0001-why-mac-mini-cluster.md).
Short version: real multi-node cluster topology on owned hardware at minimal
thermal and acoustic cost. A server rack in a home office is not viable.
Mac Minis are. The thermal constraint that shaped the hardware decision
is baked into the name.

**Why build a cluster at all?**
Vigil and WatchStation needed a production-grade operational environment —
not a laptop running Docker. Real governed AI infrastructure requires the
same rigour as any other operational platform: GitOps deployment, continuous
observability, runbook-governed procedures, multi-node resilience.
Building that environment seriously required developing platform engineering
capabilities. Those capabilities now have their own value.

**What is the AgentVector governance architecture?**
AgentVector is a framework for governed autonomous AI systems — protocols,
a law codex (Boundary, Resource, Authority), and a family of language-specific
enforcement kernels (SwiftVector, RustVector, TSVector). A jurisdiction is a
named composition of those laws for a specific domain. Vigil is the desktop
agent jurisdiction. Sentinel is the autonomous flight jurisdiction.
The Forge is where Vigil runs against real operational pressure.

See [agentincommand.ai](https://agentincommand.ai) for the full framework.

---

*The system governs. The principal commands.*
