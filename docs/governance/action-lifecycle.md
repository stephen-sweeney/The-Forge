# Action Lifecycle

**The Forge — Governed AI Infrastructure Platform**

Propose → Evaluate → Allow / Deny / Escalate → Record

---

## The Governing Principle

**Agents propose. Platforms enforce.**

Every action an AI agent proposes — shell commands, file operations, network
calls, inference invocations — enters the governance lifecycle before execution.
The agent cannot execute directly. It can only propose.

---

## The Lifecycle

```
Agent produces action proposal
    ↓
ClawLaw governance gate receives proposal
    ↓
Policy evaluation:
  - Structural rules (resource, boundary, authority)
  - Intent evaluation (why this action?)
  - Composition check (session-level drift?)
  - Risk scoring (risk class given context)
    ↓
Verdict:
  ├── ALLOW  → Action executes → Result recorded
  ├── DENY   → Action blocked → Violation logged
  └── ESCALATE → Action paused → Human principal review
                    ↓
              Principal decides:
                ├── Approve → Action executes → Result recorded
                └── Reject  → Action blocked → Decision logged
    ↓
Evidence record written (all paths)
```

---

## The Three Verdicts

### ALLOW

The action is within declared policy boundaries. Execution proceeds.
The evidence record captures: proposal, verdict, policy matched, execution result.

### DENY

The action violates a declared policy. Execution is blocked. The agent
receives a denial with the policy reference that triggered it. The evidence
record captures: proposal, verdict, policy violated, no execution result.

Denial is a first-class outcome, not an exception. The system is designed
to deny frequently and transparently.

### ESCALATE

The action is above the configured risk threshold or matches an escalation
rule. Execution is paused. A human principal is notified and must review
before the action can proceed or be rejected.

Escalation is a policy outcome, not an error state. The governance architecture
treats human-in-the-loop review as a normal operating mode for high-risk actions.

---

## Governance Latency

The gate adds overhead to every action. Measured performance:

| Metric | Value |
|---|---|
| Median | 3.2ms |
| P95 | 8.1ms |
| P99 | 14.7ms |
| False positives | 0% (200 consecutive legitimate actions) |

The overhead is invisible in practice. If governance latency exceeds 50ms
sustained, something is wrong — see [`../operations/slo-model.md`](../operations/slo-model.md).

---

## Related Documents

- [`evidence-schema.md`](evidence-schema.md) — what gets recorded per action
- [`policy-model.md`](policy-model.md) — the rules that produce verdicts
- [`escalation-rules.md`](escalation-rules.md) — when humans are required
- [`where-kyverno-ends.md`](where-kyverno-ends.md) — why this lifecycle exists beyond admission control
