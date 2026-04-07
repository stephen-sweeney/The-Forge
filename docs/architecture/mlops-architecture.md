# MLOps Architecture

**The Forge — Governed AI Infrastructure Platform**

The model lifecycle, governed end to end.

---

## The Core Argument

DevOps gave us a discipline for shipping software reliably: declarative infrastructure,
GitOps operators, continuous observability, CI/CD pipelines. MLOps applies the same
discipline to the model lifecycle — training jobs, model registries, inference serving,
drift detection. The Forge is where both converge.

The difference is what comes after: governed inference. DevOps and MLOps govern structure.
Neither governs intent. The governance layer between a model's inference capability and
the systems it operates — intent evaluation, composition tracking, evidence chain,
human escalation — is what The Forge is built to demonstrate.

**Governing principle:** Agents propose. Platforms enforce.

---

## Hardware Tiers

The Forge implements MLOps governance across three physical tiers:

### Tier I — Control Plane

**Six Intel Mac Mini nodes** — 3 control plane, 3 worker — running Linux (K3s).

These nodes run the GitOps operator (ArgoCD), the observability stack
(Prometheus, Grafana, Loki, Alertmanager, Tempo), the CI/CD pipelines
(GitHub Actions), policy enforcement (Kyverno), the model registry (Harbor),
and secrets management (Vault, cert-manager).

Tier I is responsible for Agency Paradox criteria **04, 05, 07**:
compositional evidence capture, composition-aware evaluation infrastructure,
and principal observability dashboards.

### Tier II — Governed Execution Boundary

**M4 Pro Mac Mini** — primary edge node, running macOS.

This is the governed inference boundary. Every proposed inference action —
shell commands, file operations, network calls, model invocations — passes
through the Vigil governance gate before execution. The Vigil jurisdiction
runs the SwiftVector enforcement kernel and the WatchStation governance dashboard.

The agent running on this node cannot modify, bypass, or disable the governance
layer governing it. Structural separation of governance from the governed system
is the first and non-negotiable Agency Paradox criterion.

Tier II is responsible for Agency Paradox criteria **01, 02, 03, 06**:
separation of governance, determinism, fail-closed default, and substrate independence.

### Inference Substrate

Local inference runs on the M4 Pro via Ollama and MLX, using the Apple Neural Engine
and unified memory pool. The 32–70B parameter range is serviceable in the 24–64GB
unified memory budget without memory copies between compute domains and without cloud
dependency.

---

## The Five Phases of the ML Lifecycle on The Forge

### Phase 1 — Data and Experiment Preparation

Training data, prompt templates, and evaluation corpora are stored as versioned
artifacts in Harbor alongside container images. The same GitOps promotion pipeline
that manages service deployments manages dataset versions.

Experiment tracking is implemented at the governance layer: every training run or
fine-tuning job is a declared, auditable event with a full provenance record — not
just an MLflow entry, but a constitutional record with intent, authority, execution,
and outcome.

**Tools:** Harbor (OCI artifact registry), GitOps manifests, K8s Jobs

### Phase 2 — Training and Fine-tuning

Training runs are declared as Kubernetes Jobs managed by ArgoCD. The governed
training loop pattern wraps the training process in a constitutional state machine:

- **Budget enforcement** — parameter count, step count, and compute time are
  declared constraints, not aspirational limits. The model cannot train past them.
- **Anomaly detection** — loss spikes trigger a governed ANOMALY state before
  the backward pass, preventing silent model corruption.
- **Checkpoint governance** — checkpoints are not ad hoc saves; they are declared
  state transitions in the training constitution.

The governing pattern: state, not prompts, must be the authority over training behavior.

**Tools:** K3s Jobs, ArgoCD GitOps sync, Python constitutional wrapper (see lab series)

### Phase 3 — Model Registry and Promotion

Trained model artifacts — quantized weights, LoRA adapters, evaluation results —
are versioned in Harbor alongside the container images they will serve from.
The same GitOps promotion model that promotes software through staging → production
promotes model artifacts.

A model is not promoted to the inference boundary without:
1. A passing evaluation artifact in Harbor
2. A governance-reviewed promotion decision (Vigil ALLOW verdict)
3. A provenance record linking training run → evaluation → promotion decision

**Tools:** Harbor (OCI), ArgoCD promotion, Vigil governance gate

### Phase 4 — Inference Serving

Local inference runs on the M4 Pro via Ollama (HTTP API, GGUF quantized models)
and MLX (native Apple Silicon framework, Python API). The Apple Neural Engine
handles inference acceleration on the unified memory pool.

Every inference call that produces an agent action enters the Vigil governance
lifecycle:

```
Inference output → Action proposal → Vigil evaluation → Allow / Deny / Escalate → Record
```

The governance evaluation happens before execution, not after. Denial is
a first-class outcome, not an exception. Escalation to human principal review
is a declared policy outcome for actions above the configured risk threshold.

**Tools:** Ollama, MLX, Vigil jurisdiction, SwiftVector enforcement kernel

### Phase 5 — Observability, Drift Monitoring, and Evidence

The ISR (Intelligence, Surveillance, Reconnaissance) framework maps directly to
the three observability signal types. This is structural, not metaphorical.

| ISR Function | Observability Equivalent | MLOps Application | Tool |
|---|---|---|---|
| **Intelligence** — reconstruct what happened | **Traces** — distributed request reconstruction | Inference provenance · session reconstruction | Tempo / OpenTelemetry |
| **Surveillance** — continuous monitoring of known indicators | **Metrics** — time-series measurement of defined signals | Token throughput · latency · governance evaluation time · drift scores | Prometheus / Grafana |
| **Reconnaissance** — active investigation of unknown territory | **Logs** — raw event records for open-ended investigation | Session logs · governance decision records · behavioral anomaly investigation | Loki |

Each signal type answers a different operational question. Conflating them produces
dashboards that look impressive and tell you nothing under pressure.

**Drift monitoring** uses the Reconnaissance (log) channel: open-ended investigation
of behavioral degradation that has not yet manifested as a metric deviation.
The composition tracer adds the cross-session dimension: behavioral patterns
across sessions that no single-session metric will detect.

**The evidence schema** captures the full provenance chain per governed action:

```
{
  session_id:       string
  action_id:        string
  timestamp:        ISO8601
  prompt_hash:      string          // SHA256 of input prompt
  proposed_action:  ActionRecord    // what the agent proposed
  evaluation:       Verdict         // ALLOW | DENY | ESCALATE
  policy_matched:   PolicyRef[]     // which rules applied
  composition_state: CompositionSnapshot  // session-level context at evaluation time
  execution_result: ExecutionRecord | null  // null if DENY
  principal_review:  ReviewRecord | null   // null unless ESCALATE
  latency_ms:       number
}
```

This record is the audit artifact. It is also the MLOps experiment record.
They are the same thing at the governance layer.

---

## The Stack in Operational Order

```
GitHub (source of truth)
  ↓ push → GitHub Actions CI
    → lint · test · build container image
    → push to Harbor (GHCR or self-hosted)
    → Kyverno policy dry-run on manifests
  ↓ ArgoCD detects drift
    → syncs cluster state to declared manifests
  ↓ Workloads running on K3s
    → metrics → Prometheus
    → logs → Loki
    → traces → Tempo
    → dashboards → Grafana
    → alerts → Alertmanager → PagerDuty
  ↓ Inference requests reach M4 Pro edge node
    → Ollama / MLX serves model
    → Agent produces action proposal
    → Vigil governance gate evaluates
    → ALLOW / DENY / ESCALATE
    → Evidence record written to WatchStation
    → Governance metrics → Prometheus
```

---

## ADR References

The architecture decisions that shaped this design:

- `0001-why-mac-mini-cluster.md` — hardware rationale
- `0002-argocd-over-flux.md` — GitOps operator selection
- `0003-kyverno-before-custom-governance.md` — why structural policy comes first
- `0004-observability-before-automation.md` — the ISR sequencing argument
- `0005-why-governance-belongs-in-control-plane.md` — tier separation
- `0006-mlops-on-kubernetes.md` — why K8s primitives over managed MLOps platforms

---

## What Kyverno Provides and What It Cannot

Kyverno (and OPA/Gatekeeper) enforce structural rules at Kubernetes admission:
does this resource conform to declared constraints? They answer structural questions
about configuration objects.

The Vigil governance layer addresses what admission control cannot:

| Capability | Kyverno | Vigil |
|---|---|---|
| Resource validation | ✓ | — |
| Structural policy enforcement | ✓ | — |
| Static rule evaluation | ✓ | — |
| Intent evaluation | ✗ | ✓ |
| Composition tracking across a session | ✗ | ✓ |
| Probabilistic risk scoring | ✗ | ✓ |
| Human escalation as first-class policy outcome | ✗ | ✓ |
| Provenance chain from prompt to execution | ✗ | ✓ |
| Evidence schema per governed action | ✗ | ✓ |

These are not competing systems. Kyverno governs the Kubernetes control plane.
Vigil governs the inference boundary. Both are necessary. Neither is sufficient alone.

See `docs/governance/where-kyverno-ends.md` for the full position paper.

---

## Phase Roadmap

### Phase 1 — Foundation (active)
- [ ] Cluster GitOps-managed by ArgoCD
- [ ] Full observability stack deployed and dashboards live
- [ ] Kyverno policies enforced and documented
- [ ] Alertmanager routing to on-call
- [ ] Harbor registry operational (container images)
- [ ] First three ADRs written
- [ ] SLOs defined for platform services

### Phase 2 — MLOps Infrastructure
- [ ] Harbor extended for model artifact storage
- [ ] GitHub Actions pipeline: build → GHCR → ArgoCD sync
- [ ] Training job templates: K8s Jobs with constitutional wrapper
- [ ] Prometheus metrics extended for inference signals
- [ ] Token throughput and latency SLOs defined
- [ ] Drift monitoring rules in Loki

### Phase 3 — Governance Integration
- [ ] Vigil / WatchStation deployed as cluster workload
- [ ] Governed inference demo: Allow / Deny / Escalate scenarios
- [ ] Evidence schema implemented and populated
- [ ] Human-in-the-loop approval flow working
- [ ] Full provenance chain: training artifact → inference call → governed action → evidence record
- [ ] Position paper published: "Where Kyverno Ends and Governed Autonomy Begins"

---

## Author

Stephen Sweeney
The Forge: [github.com/macsweeney/the-forge](https://github.com/macsweeney/the-forge)
Governance framework: [agentincommand.ai](https://agentincommand.ai)
Silicon: [macsweeney.tech/silicon](https://macsweeney.tech/silicon)
