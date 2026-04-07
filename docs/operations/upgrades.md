# Upgrades

**Status:** Draft
**The Forge — Governed AI Infrastructure Platform**

Preflight checks, rollout order, and rollback procedures.

---

## Purpose

This runbook documents the procedure for upgrading K3s, Helm charts, and
platform services on The Forge. The rollout order respects node specialization:
observability (worker-05) must be confirmed healthy before upgrading nodes
it monitors.

---

## Content

*Upgrade procedures, preflight checklists, and rollback steps to be
documented during Phase 1 as the cluster reaches operational maturity.*

---

## Related Documents

- [`bootstrap.md`](bootstrap.md) — initial cluster bring-up
- [`node-replacement.md`](node-replacement.md) — single-node procedures
- [`observability.md`](observability.md) — confirming health during upgrades
