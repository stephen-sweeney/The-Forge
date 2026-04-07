# Demo: Escalated Action (ESCALATE Scenario)

**Status:** Draft
**The Forge — Governed AI Infrastructure Platform**

---

## Purpose

This demo walks through the human-in-the-loop escalation flow: an agent
proposes a high-risk action, the ClawLaw governance gate issues an ESCALATE
verdict, the action is paused, a human principal reviews and decides, and
the outcome is recorded.

---

## Scenario

An agent proposes an action that exceeds the risk threshold: a destructive
operation, a credential access, or a network-external call. The action is
not clearly forbidden (DENY), but it is above the threshold where automated
approval is appropriate.

---

## Expected Flow

1. Agent produces high-risk action proposal
2. ClawLaw evaluates: risk score exceeds escalation threshold
3. Verdict: **ESCALATE**
4. Action is paused (not denied, not allowed)
5. Human principal is notified via WatchStation dashboard
6. Principal reviews: proposal, risk score, composition context
7. Principal approves or rejects
8. If approved: action executes, evidence record includes principal review
9. If rejected: action blocked, evidence record includes rejection reason

---

## Content

*Step-by-step walkthrough with WatchStation screenshots and approval flow
to be produced during Phase 3.*

---

## Related Demos

- [`governed-deployment.md`](governed-deployment.md) — ALLOW scenario
- [`denied-action.md`](denied-action.md) — DENY scenario
