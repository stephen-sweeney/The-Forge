# Demo: Governance Split — Policy Update in Cluster, Enforcement on M4 Pro

**Status:** Draft
**The Forge — Governed AI Infrastructure Platform**

---

## Purpose

This demo demonstrates the governance split architecture in action: a policy
update is committed through GitOps, deployed to the cluster governance proxy
on worker-02, distributed to the M4 Pro enforcement layer, and immediately
applied to a subsequent agent action — proving that policy management and
policy enforcement are operationally separate but functionally coordinated.

---

## Scenario

1. A new escalation rule is committed to the GitOps repo
2. ArgoCD syncs the policy change to worker-02 (governance proxy)
3. worker-02 distributes the updated policy to the M4 Pro enforcement layer
4. An agent proposes an action that matches the new escalation rule
5. The M4 Pro enforcement layer applies the new policy and issues ESCALATE

---

## Content

*Step-by-step walkthrough with GitOps commit, ArgoCD sync, and enforcement
screenshots to be produced during Phase 3.*

---

## Related Demos

- [`governed-deployment.md`](governed-deployment.md) — ALLOW scenario
- [`denied-action.md`](denied-action.md) — DENY scenario
- [`escalated-action.md`](escalated-action.md) — ESCALATE scenario
