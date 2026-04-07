# Bootstrap

**Status:** Draft
**The Forge — Governed AI Infrastructure Platform**

Cluster bring-up procedure.

---

## Purpose

This runbook documents the procedure for bootstrapping The Forge from bare
hardware to a functioning K3s cluster with GitOps management, observability,
and policy enforcement. The procedure covers: Linux installation on Intel
Mac Minis, K3s installation and join, ArgoCD bootstrap, and initial workload
deployment.

---

## Prerequisites

- Six Intel Mac Minis with Ubuntu 22.04 LTS installed
- Static IP assignments configured (see [`../architecture/network-topology.md`](../architecture/network-topology.md))
- SSH access configured for all nodes
- GitHub repository with cluster manifests

---

## Content

*Step-by-step bootstrap procedure to be documented during Phase 1.
See `scripts/bootstrap-node.sh` for the per-node provisioning script.*

---

## Related Documents

- [`../architecture/cluster-overview.md`](../architecture/cluster-overview.md) — node roles and topology
- [`node-replacement.md`](node-replacement.md) — drain, reprovision, rejoin
- [`upgrades.md`](upgrades.md) — preflight, rollout order, rollback
