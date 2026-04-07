# Demo: Governed Deployment (ALLOW Scenario)

**Status:** Draft
**The Forge — Governed AI Infrastructure Platform**

---

## Purpose

This demo walks through a governed deployment where an agent proposes a
legitimate action, the ClawLaw governance gate evaluates it, issues an
ALLOW verdict, and the action executes with a full evidence record.

---

## Scenario

An agent proposes deploying a new version of a service to the cluster.
The action is within declared policy boundaries: the deployment target
is an authorized namespace, the image comes from Harbor, and the agent
has the required authority level.

---

## Expected Flow

1. Agent produces deployment proposal
2. ClawLaw evaluates: boundary check (authorized namespace), resource check
   (within budget), authority check (agent has deploy permission)
3. Verdict: **ALLOW**
4. Deployment executes via ArgoCD sync
5. Evidence record written with full provenance

---

## Content

*Step-by-step walkthrough with terminal output and dashboard screenshots
to be produced during Phase 3.*

---

## Related Demos

- [`denied-action.md`](denied-action.md) — DENY scenario
- [`escalated-action.md`](escalated-action.md) — ESCALATE scenario with human approval
