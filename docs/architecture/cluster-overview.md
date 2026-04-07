# Cluster Overview

**The Forge — Governed AI Infrastructure Platform**

Node roles, hardware rationale, and cluster topology.

---

## The Intel Cluster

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

---

## Node Specialization

The five workers are not interchangeable. Each has a specific service boundary.
That specialization is intentional — it mirrors real production platform topology
and produces real operational lessons about service isolation that a single-node
cluster cannot teach.

### k3s-ctrl-01 — Control Plane

K3s API server, etcd, kube-scheduler, controller-manager. The control plane
is a single node in the current configuration. Three-node control plane HA
is a Phase 4 milestone.

**Hardware:** Intel Core i5 · 16GB RAM · 256GB SSD · 1GbE · static IP .101

### k3s-worker-01 — Primary Workloads

Harbor (OCI artifact registry for containers and model artifacts), Vault
(secrets management). The artifact registry is the center of gravity for
the MLOps lifecycle — every model artifact, every container image, every
versioned weight file is promoted through Harbor.

**Hardware:** Intel Core i5 · 16GB RAM · 256GB SSD · 1GbE · static IP .102

### k3s-worker-02 — Agent Ingress

Nginx ingress controller. ClawLaw governance proxy. This node is the
network boundary between the outside world and the cluster, and it carries
the policy management component of the governance architecture.

See [`governance-split.md`](governance-split.md) for the central architectural decision.

**Hardware:** Intel Core i5 · 8GB RAM · 256GB SSD · 1GbE · static IP .103

### k3s-worker-03 — Delivery Pipeline

GitHub Actions self-hosted runner. ArgoCD. The node that translates
source control events into cluster state changes. The delivery pipeline
is the mechanism by which both application containers and model artifacts
are promoted from GitHub through Harbor into the cluster.

**Hardware:** Intel Core i5 · 8GB RAM · 512GB SSD · 1GbE · static IP .104

### k3s-worker-04 — Artifact Store

PostgreSQL. MinIO. Persistent storage for structured data and object storage
for unstructured artifacts. Training datasets, evaluation results, experiment
records, audit logs.

**Hardware:** Intel Core i5 · 8GB RAM · 1TB SSD · 1GbE · static IP .105

### k3s-worker-05 — Telemetry and Audit

Prometheus. Grafana. Loki. Alertmanager. The dedicated observability node.
Isolation here is deliberate: when a workload on another node is misbehaving,
the telemetry node needs to be observable and functional. Mixing observability
with general workloads defeats its purpose under pressure.

**Hardware:** Intel Core i5 · 8GB RAM · 256GB SSD · 1GbE · static IP .106

---

## The Proposed Seventh Node

### k3s-worker-06 — Apple Silicon Inference Endpoint (proposed)

A repurposed older Mac Studio joining as a K3s worker. The role is specific:
bring inference inside the cluster as a schedulable Kubernetes workload.

Without this node, inference happens outside K3s. The cluster manages model
artifacts, training jobs, and deployment manifests — but the actual inference
serving step runs on external hardware. The MLOps pipeline breaks at its most
critical transition.

With worker-06 inside K3s, the full MLOps pipeline becomes operational:
training job → artifact promotion → inference deployment → metrics → governance
gate → evidence record.

The node also introduces a heterogeneous cluster: x86 control plane, x86
workers, ARM64 inference endpoint. Mixed-architecture clusters are production
reality — AWS Graviton nodes in EKS are the common case. Scheduling inference
workloads to an ARM64 node via taints and affinity rules is real platform
engineering skill.

---

## The Three-Tier Architecture

```
┌───────────────────────────────────────────────────────────────────┐
│  TIER I · THE FORGE · Platform Layer              K3s v1.28.4     │
│  MLOps control plane                                              │
├───────────────┬───────────────┬───────────────┬───────────────────┤
│ k3s-ctrl-01   │ k3s-worker-01 │ k3s-worker-02 │ k3s-worker-03     │
│ Control plane │ Workloads     │ Agent ingress  │ Delivery pipeline │
│               │ Harbor·Vault  │ Nginx·ClawLaw  │ GitHub·ArgoCD     │
│               │               │ proxy          │                   │
├───────────────┴───────────────┴───────────────┴───────────────────┤
│ k3s-worker-04          │ k3s-worker-05                            │
│ Artifact store         │ Telemetry · audit                        │
│ PostgreSQL · MinIO     │ Prometheus·Grafana·Loki                  │
└────────────────────────┴──────────────────────────────────────────┘
            │ policy · deployment · telemetry
            ▼
┌───────────────────────────────────────────────────────────────────┐
│  TIER II · GOVERNED EXECUTION BOUNDARY            ClawLaw v0.3.2  │
│  Mac Mini M4 Pro · 64GB unified memory                            │
│  Pre-commit gate · fail-closed · Median 3.2ms gate latency       │
└───────────────────────────────────────────────────────────────────┘
            │ governed inference requests · audit stream
            ▼
┌───────────────────────────────────────────────────────────────────┐
│  TIER III · INFERENCE SUBSTRATE                                   │
│  Mac Studio · 192GB unified memory · Neural Engine                │
│  70B model = ~40GB · 150GB headroom · ~38 tok/s                  │
└───────────────────────────────────────────────────────────────────┘
```

---

## Why Mac Minis

| Metric | Value |
|---|---|
| Idle power per node | ~8–11W |
| Cost per node (used Intel Mini) | ~$250 |
| Noise | Silent — no active cooling |
| Six-node cluster total cost | Under $1,500 |
| Six-node cluster total power | Less than a gaming PC |

The community discovered in 2005 what Apple never advertised: the Mac Mini's
thermal envelope makes it viable as always-on infrastructure. Macminicolo
was racking them before most people had heard of Kubernetes. The six-node
K3s cluster is that pattern taken seriously.

Full hardware rationale: [`docs/decisions/0001-why-mac-mini-cluster.md`](../decisions/0001-why-mac-mini-cluster.md)

---

## Related Documents

- [`network-topology.md`](network-topology.md) — switching, ingress, service exposure, trust boundaries
- [`governance-split.md`](governance-split.md) — policy management vs. enforcement separation
- [`mlops-architecture.md`](mlops-architecture.md) — the model lifecycle end to end
- [`service-boundaries.md`](service-boundaries.md) — platform, workloads, observability, governance
