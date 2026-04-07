# Escalation Rules

**Status:** Draft
**The Forge — Governed AI Infrastructure Platform**

When humans are required.

---

## Purpose

This document defines the escalation rules for the ClawLaw governance gate:
which actions require human principal review before execution, and the
criteria that trigger an ESCALATE verdict.

---

## Escalation Triggers

Escalation is a first-class policy outcome, not an exception path. The
following conditions trigger an ESCALATE verdict:

- Action risk score exceeds the configured threshold
- Action type is in the always-escalate category (destructive operations,
  network-external calls, credential access)
- Composition tracking detects cumulative drift above threshold
- Policy conflict: multiple policies produce contradictory verdicts
- Unknown action type: action does not match any declared policy

---

## The Human-in-the-Loop Flow

1. Action is paused (not denied, not allowed)
2. Human principal is notified via WatchStation dashboard
3. Principal reviews: proposed action, risk score, composition context, policy matches
4. Principal decides: approve or reject
5. Decision is recorded in the evidence schema
6. Action proceeds (if approved) or is blocked (if rejected)

---

## Content

*Detailed escalation thresholds, notification mechanisms, and approval
flow implementation to be documented during Phase 3.*

---

## Related Documents

- [`action-lifecycle.md`](action-lifecycle.md) — the ESCALATE verdict path
- [`policy-model.md`](policy-model.md) — risk classes that trigger escalation
- [`evidence-schema.md`](evidence-schema.md) — principal_review field
