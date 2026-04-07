# Network Topology

**Status:** Draft
**The Forge — Governed AI Infrastructure Platform**

Switching, ingress, service exposure, and trust boundaries.

---

## Purpose

This document describes the network architecture of The Forge: the physical
switching layer connecting six Intel Mac Mini nodes, the Kubernetes networking
model (K3s with Flannel CNI), ingress routing (Nginx), DNS (CoreDNS), and
the trust boundaries between Tier I (cluster), Tier II (M4 Pro governance
boundary), and Tier III (Mac Studio inference substrate).

---

## Physical Network

All six K3s nodes connect to a 1GbE unmanaged switch. Static IP assignments:

| Node | IP | Role |
|---|---|---|
| k3s-ctrl-01 | .101 | Control plane |
| k3s-worker-01 | .102 | Primary workloads |
| k3s-worker-02 | .103 | Agent ingress |
| k3s-worker-03 | .104 | Delivery pipeline |
| k3s-worker-04 | .105 | Artifact store |
| k3s-worker-05 | .106 | Telemetry |

The M4 Pro (Tier II) and Mac Studio (Tier III) are on the same physical
network but are not K3s nodes. Communication between tiers is over HTTP/gRPC
with authenticated channels.

---

## Content

*Network diagrams, Tailscale mesh configuration, ingress rules, and
certificate management details to be documented during Phase 1.*

---

## Related Documents

- [`cluster-overview.md`](cluster-overview.md) — node roles and hardware
- [`governance-split.md`](governance-split.md) — trust boundaries between tiers
- [`service-boundaries.md`](service-boundaries.md) — service exposure model
