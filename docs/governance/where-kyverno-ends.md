# Where Kyverno Ends and Governed Autonomy Begins

**The Forge — Governed AI Infrastructure Platform**

Positioning the governance architecture against the existing Kubernetes policy ecosystem.

---

## What Kyverno Does Well

Kyverno (and OPA/Gatekeeper) enforce structural rules at Kubernetes admission:
does this resource conform to declared constraints?

- **Admission control** — validates and mutates Kubernetes resources on creation
- **Policy enforcement** — enforces resource constraints, naming conventions, label requirements
- **Static rule evaluation** — deterministic decisions on deterministic inputs

These are necessary capabilities. The Forge uses Kyverno for exactly this purpose.

---

## What Kyverno Cannot Do

Kyverno reasons about *structure*, not *intent*. It answers: "does this resource
match the declared constraints?" It cannot answer: "should this action be permitted
given what the agent has already done in this session?"

| Capability | Kyverno | ClawLaw / Vigil |
|---|---|---|
| Resource validation | Yes | — |
| Structural policy enforcement | Yes | — |
| Static rule evaluation | Yes | — |
| Intent evaluation | No | Yes |
| Composition tracking across a session | No | Yes |
| Probabilistic risk scoring | No | Yes |
| Human escalation as first-class policy outcome | No | Yes |
| Provenance chain from prompt to execution | No | Yes |
| Evidence schema per governed action | No | Yes |

---

## Where ClawLaw and the Governance Control Plane Begin

The governance layer addresses what admission control cannot:

- **Intent evaluation** — why is this action being proposed? The evaluation
  considers the stated objective, not just the structural form.
- **Composition tracking** — do individually valid actions collectively constitute
  scope creep? A sequence of ALLOW verdicts can still represent a drift pattern.
- **Probabilistic risk scoring** — what is the risk class of this action given
  current session context?
- **Human-in-the-loop escalation** — when should a human principal approve before
  execution? This is a first-class policy outcome, not an exception path.
- **Evidence capture** — full provenance chain from prompt to execution to audit
  record. Every governed action produces an evidence artifact.

---

## These Are Not Competing Systems

Kyverno governs the Kubernetes control plane. ClawLaw governs the inference
boundary. Both are necessary. Neither is sufficient alone.

Kyverno ensures that the infrastructure is correctly configured.
ClawLaw ensures that the AI operating on that infrastructure is correctly governed.

The Forge runs both because real governed AI infrastructure requires both
structural policy and intent-aware governance.

---

## The Naming Hierarchy

- **Kyverno** — Kubernetes admission policy (structural rules)
- **ClawLaw** — the pre-commit governance gate (evaluates every proposed action)
- **Vigil** — the desktop agent jurisdiction (composition of AgentVector laws)
- **SwiftVector** — the enforcement kernel (Swift implementation)
- **AgentVector** — the governance framework (protocols, law codex, kernels)

---

## Related Documents

- [`action-lifecycle.md`](action-lifecycle.md) — propose → evaluate → allow/deny/escalate → record
- [`evidence-schema.md`](evidence-schema.md) — what gets recorded per governed action
- [`policy-model.md`](policy-model.md) — rules, risk classes, scope definitions
- [`../architecture/governance-split.md`](../architecture/governance-split.md) — policy management vs. enforcement
- [`../decisions/0003-kyverno-before-custom-governance.md`](../decisions/0003-kyverno-before-custom-governance.md) — why structural policy comes first
