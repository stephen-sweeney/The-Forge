# Node Replacement

**Status:** Draft
**The Forge — Governed AI Infrastructure Platform**

Drain, reprovision, and rejoin procedure.

---

## Purpose

This runbook documents the procedure for replacing a failed or degraded
node in The Forge cluster. At ~$250 per used Intel Mac Mini, node
replacement is a hardware swap followed by a software reprovision.

---

## Procedure Overview

1. **Cordon** — prevent new workloads from scheduling to the node
2. **Drain** — gracefully evict existing workloads
3. **Decommission** — remove the node from the cluster
4. **Reprovision** — install OS, configure networking, run bootstrap script
5. **Join** — add the new node to the K3s cluster
6. **Verify** — confirm node health and workload restoration

---

## Content

*Detailed steps with kubectl commands and verification checks to be
documented during Phase 1.*

---

## Related Documents

- [`bootstrap.md`](bootstrap.md) — initial provisioning procedure
- [`../architecture/cluster-overview.md`](../architecture/cluster-overview.md) — node roles
