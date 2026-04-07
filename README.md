# The Forge

**Governed AI Infrastructure Platform**

A six-node Kubernetes cluster, a governed execution boundary, and a high-capacity
inference substrate — the operational environment where ClawLaw runs against
real workloads and the MLOps lifecycle closes end to end.

---

## Why This Exists

ClawLaw needed a serious operational home.

A single machine running Docker is not an operational environment. A governed AI
system requires real infrastructure: multi-node resilience, GitOps deployment,
continuous observability, CI/CD pipelines, and runbook-governed procedures.
It requires the disciplines of platform engineering — not as learning objectives,
but as prerequisites for operating something real.

So The Forge was built — a six-node Kubernetes cluster on Intel Mac Minis, an M4 Pro
as the governed execution boundary, and a Mac Studio as the high-capacity inference
substrate. The cluster gives ClawLaw a production-grade platform. The governance
architecture gives the platform something most Kubernetes clusters lack: a pre-commit
gate between an AI agent's reasoning and the systems it operates.

Building it properly required developing genuine platform engineering capability.
That is a secondary outcome of building something real, not the primary purpose.

**The governing principle:** agents propose, platforms enforce.

> "If you're shooting, you're losing." — 19D Cavalry Scout doctrine.
> The map should prevent the conflict, not react to it.
> In platform terms: your observability should see the degradation
> before the customer does.

---

## The Architecture

The Forge is three tiers. Each tier has a distinct operational role. The boundaries
between them are deliberate.

```
┌─────────────────────────────────────────────────────────────────┐
│  TIER I · THE FORGE · Platform Layer          K3s v1.28.4       │
│  MLOps control plane                                            │
├───────────────┬───────────────┬───────────────┬─────────────────┤
│ k3s-ctrl-01   │ k3s-worker-01 │ k3s-worker-02 │ k3s-worker-03   │
│ Control plane │ Workloads     │ Agent ingress  │ Delivery        │
│               │ Harbor·Vault  │ Nginx·ClawLaw  │ pipeline        │
│               │               │ proxy          │ GitHub·ArgoCD   │
├───────────────┴───────────────┴───────────────┴─────────────────┤
│ k3s-worker-04          │ k3s-worker-05                          │
│ Artifact store         │ Telemetry · audit                      │
│ PostgreSQL · MinIO     │ Prometheus·Grafana·Loki                │
├────────────────────────┴────────────────────────────────────────┤
│ k3s-worker-06  ◀── PROPOSED                                     │
│ Apple Silicon inference endpoint                                │
│ Mac Studio (older) · 24GB · Ollama · MLX · K3s node            │
│ Closes the MLOps pipeline inside the cluster                    │
└─────────────────────────────────────────────────────────────────┘
          │ policy · deployment · telemetry
          ▼
┌─────────────────────────────────────────────────────────────────┐
│  TIER II · GOVERNED EXECUTION BOUNDARY        ClawLaw v0.3.2    │
│  Pre-commit gate · fail-closed                                  │
├─────────────────────────────────────────────────────────────────┤
│  Mac Mini M4 Pro · 64GB unified memory                          │
│  ClawLaw enforcement kernel · OpenClaw · Ollama · MLX           │
│  Every action evaluated before execution                        │
│  ALLOW · DENY · ESCALATE · Median 3.2ms gate latency           │
└─────────────────────────────────────────────────────────────────┘
          │ governed inference requests · audit stream
          ▼
┌─────────────────────────────────────────────────────────────────┐
│  TIER III · INFERENCE SUBSTRATE                                 │
├─────────────────────────────────────────────────────────────────┤
│  Mac Studio · 192GB unified memory                              │
│  Neural Engine · Ollama · MLX                                   │
│  70B model = ~40GB used · 150GB headroom · ~38 tok/s           │
│  Not a K3s node — model serving behind ClawLaw gate            │
└─────────────────────────────────────────────────────────────────┘
```

---

## Tier I — The Platform

### The Intel Cluster

Six Intel Mac Minis running Linux (K3s). One control node. Five workers,
each with a specific operational responsibility.

Intel, not Apple Silicon. The Darwin heritage is in the practitioner,
not the nodes. This choice is not a compromise — it is the right hardware
for this role. Intel Mac Minis at roughly $250 used draw approximately
8–11 watts idle. The six-node cluster runs on less power than a gaming PC,
generates no meaningful noise, and sits on a shelf. A server rack in a home
office is not viable. This is.

The cluster was validated over 30 consecutive days: 100% uptime across all six
nodes, zero unexpected etcd leader elections, automatic certificate rotation on
day 22. The thermal constraint that shaped the hardware decision is baked into
the name.

### Node Specialization

The five workers are not interchangeable. Each has a specific service boundary.
That specialization is intentional — it mirrors real production platform topology
and produces real operational lessons about service isolation that a single-node
cluster cannot teach.

**k3s-ctrl-01 — Control plane**
K3s API server, etcd, kube-scheduler, controller-manager. The control plane
is a single node in the current configuration. Three-node control plane HA
is a Phase 2 milestone.

**k3s-worker-01 — Primary workloads**
Harbor (OCI artifact registry for containers and model artifacts), Vault
(secrets management). The artifact registry is the center of gravity for
the MLOps lifecycle — every model artifact, every container image, every
versioned weight file is promoted through Harbor.

**k3s-worker-02 — Agent ingress**
Nginx ingress controller. ClawLaw governance proxy. This node is the
network boundary between the outside world and the cluster, and it carries
the policy management component of the governance architecture.
See [The Governance Split](#the-governance-split) below.

**k3s-worker-03 — Delivery pipeline**
GitHub Actions self-hosted runner. ArgoCD. The node that translates
source control events into cluster state changes. The delivery pipeline
is the mechanism by which both application containers and model artifacts
are promoted from GitHub through Harbor into the cluster.

**k3s-worker-04 — Artifact store**
PostgreSQL. MinIO. Persistent storage for structured data and object storage
for unstructured artifacts. Training datasets, evaluation results, experiment
records, audit logs.

**k3s-worker-05 — Telemetry and audit**
Prometheus. Grafana. Loki. Alertmanager. The dedicated observability node.
Isolation here is deliberate: when a workload on another node is misbehaving,
the telemetry node needs to be observable and functional. Mixing observability
with general workloads defeats its purpose under pressure.

### The Proposed Seventh Node

**k3s-worker-06 — Apple Silicon inference endpoint (proposed)**

A repurposed older Mac Studio joining as a K3s worker. The role is specific:
bring inference inside the cluster as a schedulable Kubernetes workload.

Without this node, inference happens outside K3s. The cluster manages model
artifacts, training jobs, and deployment manifests — but the actual inference
serving step runs on external hardware. The MLOps pipeline breaks at its most
critical transition. A model can be versioned, evaluated, and promoted through
Harbor, but it is never *deployed through the cluster*. The GitOps lifecycle
cannot close.

With worker-06 inside K3s, the full MLOps pipeline becomes operational:
training job → artifact promotion → inference deployment → metrics → governance
gate → evidence record. That is the story the cluster is being built to tell.

The node also introduces a heterogeneous cluster: x86 control plane, x86
workers, ARM64 inference endpoint. Mixed-architecture clusters are production
reality — AWS Graviton nodes in EKS are the common case. Scheduling inference
workloads to an ARM64 node via taints and affinity rules is real platform
engineering skill, not a novelty.

---

## Tier II — The Governed Execution Boundary

**Mac Mini M4 Pro · 64GB unified memory · ClawLaw v0.3.2**

The governed execution boundary. Every proposed action — shell commands,
file operations, network calls, inference invocations — passes through the
ClawLaw pre-commit gate before execution. The agent cannot modify, bypass,
or disable the layer governing it.

The M4 Pro is the right hardware for this role. The unified memory
architecture eliminates the PCIe bandwidth bottleneck between CPU and GPU,
making interactive inference viable without discrete GPU hardware. Ollama
and MLX use the Apple Neural Engine on the same unified memory pool as the
CPU. For constrained daily inference — 7B to 32B models — throughput is
genuinely usable. For the 70B test case, the 64GB budget provides headroom
that 24GB does not: the model fits without swap, leaving working memory for
governance evaluation alongside inference.

**Governance latency at real workload:** median 3.2ms, P95 8.1ms,
P99 14.7ms. Zero false positives on 200 consecutive legitimate development
actions. The governance overhead is invisible in practice.

**Three decision states:** ALLOW (proceed), DENY (blocked, violation logged),
ESCALATE (paused, human principal review required before execution continues).

---

## Tier III — The Inference Substrate

**Mac Studio · 192GB unified memory**

Not a K3s node. Model serving behind the ClawLaw gate.

The Mac Studio changes the inference equation. A 70B model at Q4_K_M
quantization uses approximately 40GB. In 192GB of unified memory that
leaves 150GB of working headroom — multiple models simultaneously, context
windows that would exhaust a 64GB system, and token generation rates that
make 70B interactive rather than experimental.

The current Mac Studio represents the present production capability.
The M5 Ultra, when it ships, is the natural next evolutionary step for
this tier: the same architectural pattern, substantially increased capacity.
The governance architecture does not change when the hardware upgrades.
That is the point.

Tier III is not a cluster workload because it should not be. The inference
substrate sits behind the governed execution boundary, not beside it.
An agent executing inside K3s cannot reach the inference substrate directly.
It proposes an inference call. ClawLaw evaluates the proposal. On ALLOW,
the call is routed to Tier III. The substrate executes. The result returns
through the governance record.

---

## The Governance Split

This is the central architectural decision of The Forge, and it reflects
a real trade-off with no cost-free resolution.

### The Problem

Moving inference inside K3s on worker-06 enables the full MLOps story.
But it creates a governance question that cannot be ignored.

Agency Paradox criterion 01 — separation of governance — holds that the
governance layer is structurally independent of the agent it governs, and
the agent cannot modify or bypass it. Physical separation on the M4 Pro is
the strongest form of that argument. The agent running inference jobs on
worker-06 operates on a different machine, on a different OS, behind a
different network boundary than the governance process evaluating its actions.

Move governance inside K3s and that argument weakens. A workload operating
inside the cluster operates on the same infrastructure tier as the layer
governing it. Kubernetes itself has the authority to modify, restart, or
redeploy any workload including governance. The governance layer becomes
a peer service.

### The Resolution

Governance is split into two layers with different infrastructure homes.

**Policy management lives inside the cluster — on worker-02.**

The rules, risk thresholds, escalation criteria, and policy versioning are
platform services. They are managed via GitOps, deployed through ArgoCD,
stored in Harbor, and fully observable through the telemetry node. Governance
policy gets the same operational treatment as any other critical platform
service: versioned, tested, promoted, monitored, and alertable.

This is the operationally honest position. In production AI systems,
governance policy cannot live on dedicated external hardware. It must be
managed at platform scale, with the same rigor applied to any other system
configuration. Worker-02 carries the ClawLaw governance proxy — the component
responsible for policy management, policy distribution, and routing enforcement
decisions to the Tier II boundary.

**Policy enforcement stays on the M4 Pro — physically separate.**

The pre-commit gate that evaluates each proposed action and issues a verdict
runs on Tier II hardware the cluster cannot reach as a workload. The cluster
pushes updated policy to the enforcement layer. The enforcement layer applies
it. An agent operating inside K3s cannot modify the enforcement process
because that process runs on a separate machine.

Criterion 01 holds: the enforcement boundary is physically independent of
the workloads it governs. The agent can be fully operational inside K3s
while the layer that gates its actions remains structurally unreachable.

### Why This Pattern Matters Beyond the Lab

This is not a homelab workaround. It is the production-viable pattern for
governed AI systems at any scale.

An enterprise deploying governed AI cannot rely on physical separation
indefinitely — at scale, every enforcement boundary will be a logical
boundary. But the pattern of separating policy management (operationally
managed, platform-deployed, GitOps-controlled) from policy enforcement
(structurally isolated, independently operated, physically or logically
separate from governed workloads) is the right architecture at any scale.

The Forge makes that pattern operational and observable. That is the
position paper. That is the content.

This is also exactly where Kyverno ends. Kyverno — and OPA/Gatekeeper —
enforce structural rules at Kubernetes admission. They do not evaluate
intent. They do not track composition across a session. They do not issue
probabilistic risk scores. They do not route to human escalation as a
first-class policy outcome. They do not capture a provenance chain from
prompt to execution to audit record.

ClawLaw addresses what admission control cannot. The Forge is where that
claim is demonstrated under real operational conditions, not stated as a thesis.

---

## The MLOps Lifecycle on The Forge

With the proposed seventh node in place, the full model lifecycle runs
inside a single operational environment:

```
GitHub (source of truth)
  ↓ push
GitHub Actions runner (worker-03)
  → lint · test · build container or training job
  → push artifact to Harbor (worker-01)
  → Kyverno policy dry-run on manifests
ArgoCD (worker-03) detects drift
  → syncs cluster state to declared manifests
Training job scheduled to worker-06 (Apple Silicon)
  → governed training loop: budget-constrained, anomaly-detecting
  → output artifact pushed to Harbor
  → evaluation job runs, results written to MinIO (worker-04)
Model promoted through Harbor
  → ClawLaw governance proxy (worker-02) evaluates promotion
  → ALLOW: inference deployment manifest updated
  → ArgoCD syncs inference serving to worker-06
Inference request arrives at worker-02 (agent ingress)
  → routed to ClawLaw enforcement layer (M4 Pro · Tier II)
  → ALLOW · DENY · ESCALATE verdict issued
  → on ALLOW: inference call routed to execution
  → execution result returned
  → evidence record written to MinIO (worker-04)
Metrics and logs flow to worker-05
  → Prometheus: token throughput · latency · governance evaluation time
  → Loki: session logs · governance decision records
  → Grafana: dashboards for both infrastructure and model health
  → Alertmanager: pages on SLO breach
```

The evidence record that closes the loop is the audit artifact and the
MLOps experiment record simultaneously. They are the same object at the
governance layer.

---

## The Observability Model

The Forge applies the ISR intelligence framework to observability. This
mapping is structural, not metaphorical.

| ISR Function | Observability Equivalent | MLOps Application | Tool |
|---|---|---|---|
| **Intelligence** — reconstruct what happened | **Traces** — distributed request reconstruction | Inference provenance · session reconstruction | Tempo · OpenTelemetry |
| **Surveillance** — continuous monitoring of known indicators | **Metrics** — time-series measurement of defined signals | Token throughput · latency · governance evaluation time · drift scores | Prometheus · Grafana |
| **Reconnaissance** — active investigation of unknown territory | **Logs** — raw event records for open-ended investigation | Session logs · governance decisions · behavioral anomaly investigation | Loki |

Each data type answers a different operational question. Conflating them
produces dashboards that look impressive and tell you nothing under pressure.

---

## The Hardware Argument

The lab has three distinct hardware stories. Each generates different content.

**Intel Mac Mini — the accidental server pattern.**
The community discovered in 2005 what Apple never advertised: the Mac Mini's
thermal envelope makes it viable as always-on infrastructure. Macminicolo
was racking them before most people had heard of Kubernetes. The six-node
K3s cluster is that pattern taken seriously — real multi-node topology,
real service specialization, real operational discipline, on hardware that
draws less power than a single gaming PC and makes no noise.

**M4 Pro Mac Mini — the governed edge node.**
Unified memory eliminates the PCIe bandwidth bottleneck. The Neural Engine
accelerates inference on the same memory pool as the CPU. The practical
result: a governance boundary that can evaluate actions at 3.2ms median
latency while simultaneously running the inference models it governs.
That is not a demo. It is a measured operational result on production hardware.

**Mac Studio — the inference substrate.**
192GB of unified memory changes what is possible for local inference.
A 70B model at Q4_K_M uses roughly 40GB. The remaining 150GB supports
concurrent model serving, extended context windows, and multi-agent sessions
that would exhaust smaller systems entirely. When the M5 Ultra ships,
this tier upgrades without any change to the governance architecture.
The platform abstracts the hardware. That is the point.

---

## Phase Roadmap

### Phase 1 — Foundation (active)
- [ ] Cluster GitOps-managed by ArgoCD
- [ ] Full observability stack deployed on worker-05
- [ ] Kyverno policies enforced and documented
- [ ] Alertmanager routing to on-call
- [ ] Harbor operational for container images
- [ ] First ADRs written: hardware rationale, ArgoCD selection, Kyverno-before-custom-governance
- [ ] SLOs defined for platform services

### Phase 2 — MLOps Infrastructure
- [ ] Harbor extended for model artifact storage
- [ ] GitHub Actions pipeline: build → Harbor → ArgoCD sync
- [ ] Training job templates: K8s Jobs with governed training loop wrapper
- [ ] Prometheus metrics extended for inference signals
- [ ] Token throughput and latency SLOs defined and tracked
- [ ] Drift monitoring rules in Loki
- [ ] worker-06 provisioned and joined as K3s node

### Phase 3 — Governance Integration
- [ ] ClawLaw governance proxy deployed on worker-02
- [ ] Policy management lifecycle: GitOps-managed, ArgoCD-deployed, Harbor-versioned
- [ ] Policy distribution from worker-02 to M4 Pro enforcement layer
- [ ] Full governed inference demo: Allow · Deny · Escalate scenarios
- [ ] Evidence schema implemented and populated in MinIO
- [ ] Human-in-the-loop approval flow working end-to-end
- [ ] Full provenance chain operational: training artifact → inference call → governed action → evidence record
- [ ] Position paper published: "Where Kyverno Ends and Governed Autonomy Begins"

### Phase 4 — Platform Maturity
- [ ] CKA certification
- [ ] Three-node control plane HA
- [ ] Failure drills documented with postmortem notes
- [ ] Multi-cluster: cloud bridge via Velero or ArgoCD ApplicationSet
- [ ] Platform charter and golden path documentation

---

## Key Documents

### Architecture
- `docs/architecture/cluster-overview.md` — node roles, hardware rationale, topology
- `docs/architecture/network-topology.md` — switching, ingress, service exposure, trust boundaries
- `docs/architecture/governance-split.md` — **the central architectural decision:** policy management vs. policy enforcement
- `docs/architecture/mlops-architecture.md` — the model lifecycle end to end
- `docs/architecture/service-boundaries.md` — platform, workloads, observability, governance services

### Operations
- `docs/operations/bootstrap.md` — cluster bring-up procedure
- `docs/operations/observability.md` — the full ISR-to-observability contract
- `docs/operations/upgrades.md` — preflight, rollout order, rollback
- `docs/operations/node-replacement.md` — drain, reprovision, rejoin
- `docs/operations/backup-recovery.md` — what is backed up, where, how to restore
- `docs/operations/slo-model.md` — what is measured, what pages, error budget
- `docs/operations/incident-log.md` — live operational record

### Governance
- `docs/architecture/governance-split.md` — why policy management and enforcement are separated
- `docs/governance/action-lifecycle.md` — propose → evaluate → record
- `docs/governance/policy-model.md` — rules, risk classes, scope definitions
- `docs/governance/evidence-schema.md` — what gets recorded per action
- `docs/governance/escalation-rules.md` — when humans are required
- `docs/governance/where-kyverno-ends.md` — positioning against the existing policy ecosystem

### Decisions (ADRs)
- `docs/decisions/0001-why-mac-mini-cluster.md`
- `docs/decisions/0002-argocd-over-flux.md`
- `docs/decisions/0003-kyverno-before-custom-governance.md`
- `docs/decisions/0004-observability-before-automation.md`
- `docs/decisions/0005-why-governance-belongs-in-control-plane.md`
- `docs/decisions/0006-governance-split.md` ← new, highest priority
- `docs/decisions/0007-mlops-on-kubernetes.md`

### Demos
- `docs/demos/governed-deployment.md` — allow scenario
- `docs/demos/denied-action.md` — deny scenario with policy output
- `docs/demos/escalated-action.md` — human approval flow
- `docs/demos/governance-split-demo.md` — policy update in cluster, enforcement on M4 Pro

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
│   └── governance-demo/    ← ClawLaw proxy · enforcement integration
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

**Phase 1 — active.**

Cluster operational. GitOps bootstrapping in progress. Observability stack
deploying on worker-05. First ADRs being written. Governance split architecture
decision documented. Cloud backup target connecting.

See `roadmap.md` for the full phased plan.

---

## Author

Stephen Sweeney — thirty years on the Apple platform.
Linux infrastructure → iOS engineering → aviation software → AI governance infrastructure.

The career arc: [macsweeney.tech](https://macsweeney.tech)
The governance framework: [agentincommand.ai](https://agentincommand.ai)
The position paper: [The Agency Paradox](https://macsweeney.tech/silicon)
Contact: [stephen@agentincommand.ai](mailto:stephen@agentincommand.ai)

---

*The system governs. The principal commands.*
