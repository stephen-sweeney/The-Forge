# Demo: Denied Action (DENY Scenario)

**Status:** Draft
**The Forge — Governed AI Infrastructure Platform**

---

## Purpose

This demo walks through a governed action where an agent proposes an action
that violates declared policy. The ClawLaw governance gate issues a DENY
verdict, the action is blocked, and a violation record is produced.

---

## Scenario

An agent proposes accessing a filesystem path outside its declared boundary,
or attempting a network call to an unauthorized endpoint. The policy boundary
law is violated.

---

## Expected Flow

1. Agent produces action proposal
2. ClawLaw evaluates: boundary check fails (unauthorized scope)
3. Verdict: **DENY**
4. Action is blocked — agent receives denial with policy reference
5. Violation record written to evidence store
6. Denial appears in Grafana governance dashboard

---

## Content

*Step-by-step walkthrough with policy output and dashboard screenshots
to be produced during Phase 3.*

---

## Related Demos

- [`governed-deployment.md`](governed-deployment.md) — ALLOW scenario
- [`escalated-action.md`](escalated-action.md) — ESCALATE scenario
