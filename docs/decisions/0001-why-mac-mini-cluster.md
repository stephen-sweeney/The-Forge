# ADR-0001: Why a Mac Mini Cluster

**Status:** Accepted
**Date:** 2026
**Context:** The Forge · Governed AI Infrastructure Platform

---

## Context

The Forge requires a multi-node Kubernetes cluster that runs continuously
in a home office. The infrastructure must support real operational practice:
multi-node resilience, service isolation, GitOps deployment, and continuous
observability. The cluster must be affordable, quiet, and thermally viable
in a residential environment.

---

## Decision

Six Intel Mac Minis running Linux (K3s). Three in the control plane role
(initially one, with three-node HA planned for Phase 4), three as workers.

---

## Rationale

### Thermal and Acoustic Viability

A server rack generates heat and noise that are not viable in a home office.
Intel Mac Minis draw approximately 8–11 watts idle per node. The six-node
cluster runs on less power than a single gaming PC and generates no meaningful
noise. This is the constraint that shaped the hardware decision and is baked
into the project name.

### Cost

Used Intel Mac Minis are approximately $250 each. Six nodes for under $1,500.
This is a fraction of the cost of equivalent enterprise server hardware and
well within hobbyist/professional development budget.

### Real Multi-Node Topology

A single machine running Docker is not an operational environment. Six
physical nodes provide:
- Real network boundaries between services
- Node failure as a genuine operational scenario (not simulated)
- Service isolation that mirrors production platform topology
- Scheduling decisions that reveal real resource contention

### The Accidental Server Pattern

The community discovered in 2005 what Apple never advertised: the Mac Mini's
thermal envelope makes it viable as always-on infrastructure. Macminicolo
was racking them in data centers before most people had heard of Kubernetes.

### Why Intel, Not Apple Silicon

The cluster nodes run Linux. Intel Mac Minis run Linux natively without
the complications of Asahi Linux on Apple Silicon. The Darwin heritage
is in the practitioner, not the nodes. Apple Silicon serves a different
role in the architecture: Tier II (M4 Pro governance boundary) and
Tier III (Mac Studio inference substrate) both run macOS natively.

---

## Alternatives Considered

### Cloud-only (EKS/GKE)

Sufficient for cloud skills demonstration but misses the hardware story,
generates ongoing cost, and provides no physical operational experience
(node replacement, network debugging, thermal management). Cloud extension
is planned for Phase 4 as a multi-cluster bridge, not a replacement.

### Raspberry Pi cluster

Lower cost per node but significantly less compute capacity. 4GB–8GB RAM
per node limits the workloads that can run. The learning value is similar
but the production-credibility gap is larger.

### Used enterprise servers

Capable but thermally and acoustically hostile to a home office. Power draw
is substantially higher. The whole point is that the cluster runs continuously
without environmental impact.

---

## Consequences

- The cluster is viable as always-on infrastructure in a residential environment
- Hardware cost is bounded and predictable (no recurring cloud bills)
- Node replacement is a $250 hardware swap, not a provisioning API call
- The thermal constraint narrative ("The Forge") is genuine, not manufactured
- Cloud skills must be demonstrated separately (Phase 4 cloud bridge)

---

*See also:*
[`docs/architecture/cluster-overview.md`](../architecture/cluster-overview.md)
