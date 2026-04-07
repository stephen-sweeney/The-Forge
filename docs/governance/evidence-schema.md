# Evidence Schema

**The Forge — Governed AI Infrastructure Platform**

What gets recorded per governed action.

---

## The Evidence Record

Every action that passes through the ClawLaw governance gate produces an
evidence record. This record is the audit artifact. It is also the MLOps
experiment record. They are the same thing at the governance layer.

```json
{
  "session_id":        "string",
  "action_id":         "string",
  "timestamp":         "ISO8601",
  "prompt_hash":       "string (SHA256 of input prompt)",
  "proposed_action":   "ActionRecord (what the agent proposed)",
  "evaluation":        "Verdict (ALLOW | DENY | ESCALATE)",
  "policy_matched":    "PolicyRef[] (which rules applied)",
  "composition_state": "CompositionSnapshot (session-level context at evaluation time)",
  "execution_result":  "ExecutionRecord | null (null if DENY)",
  "principal_review":  "ReviewRecord | null (null unless ESCALATE)",
  "latency_ms":        "number"
}
```

---

## Field Semantics

### session_id
Identifies the agent session. Composition tracking operates at this scope.
A sequence of individually valid actions within the same session can constitute
scope creep — the composition state captures the cumulative pattern.

### prompt_hash
SHA256 of the input prompt that produced the proposed action. Establishes
the provenance chain: prompt → proposed action → evaluation → execution.
The hash, not the prompt content, is stored in the evidence record.
The full prompt is available in the session log if needed for investigation.

### evaluation
One of three verdicts:
- **ALLOW** — action proceeds, execution result recorded
- **DENY** — action blocked, violation logged, execution_result is null
- **ESCALATE** — action paused, human principal review required before execution

### composition_state
A snapshot of the session-level context at evaluation time. This enables
the composition tracking that distinguishes ClawLaw from admission control:
individually valid actions that collectively represent drift are detectable
because the composition state is captured with every evaluation.

### principal_review
Populated only for ESCALATE verdicts. Records who reviewed, when, and the
decision (approve or reject). This is the human-in-the-loop audit trail.

---

## Storage

Evidence records are stored in MinIO (worker-04) as JSON objects, organized
by session and timestamp. They are queryable through the observability stack:
Loki indexes the decision records, Prometheus tracks aggregate metrics
(verdict distribution, latency, escalation queue depth), and Grafana
provides the dashboards.

---

## Related Documents

- [`action-lifecycle.md`](action-lifecycle.md) — the lifecycle that produces these records
- [`where-kyverno-ends.md`](where-kyverno-ends.md) — why evidence capture matters
- [`../operations/observability.md`](../operations/observability.md) — how evidence flows into the ISR stack
- [`../architecture/mlops-architecture.md`](../architecture/mlops-architecture.md) — evidence as MLOps experiment record
