# Roadmap

**The Forge — Governed AI Infrastructure Platform**

---

## Phase 1 — Foundation (active)

- [ ] Cluster GitOps-managed by ArgoCD
- [ ] Full observability stack deployed on worker-05
- [ ] Kyverno policies enforced and documented
- [ ] Alertmanager routing to on-call (PagerDuty / ntfy)
- [ ] Harbor operational for container images
- [ ] First ADRs written: hardware rationale, ArgoCD selection, Kyverno-before-custom-governance
- [ ] SLOs defined for platform services
- [ ] Cloud backup target connected (Velero → S3/GCS)

## Phase 2 — MLOps Infrastructure

- [ ] Harbor extended for model artifact storage
- [ ] GitHub Actions pipeline: build → Harbor → ArgoCD sync
- [ ] PR validation pipeline: helm lint → Kyverno dry-run → policy check
- [ ] Training job templates: K8s Jobs with governed training loop wrapper
- [ ] Prometheus metrics extended for inference signals
- [ ] Token throughput and latency SLOs defined and tracked
- [ ] Drift monitoring rules in Loki
- [ ] worker-06 provisioned and joined as K3s node (Apple Silicon inference endpoint)

## Phase 3 — Governance Integration

- [ ] ClawLaw governance proxy deployed on worker-02
- [ ] Policy management lifecycle: GitOps-managed, ArgoCD-deployed, Harbor-versioned
- [ ] Policy distribution from worker-02 to M4 Pro enforcement layer
- [ ] Full governed inference demo: Allow · Deny · Escalate scenarios
- [ ] Evidence schema implemented and populated in MinIO
- [ ] Human-in-the-loop approval flow working end-to-end
- [ ] Full provenance chain: training artifact → inference call → governed action → evidence record
- [ ] Position paper published: "Where Kyverno Ends and Governed Autonomy Begins"

## Phase 4 — Platform Maturity

- [ ] CKA certification
- [ ] Three-node control plane HA
- [ ] Failure drills documented with postmortem notes
- [ ] Multi-cluster: cloud bridge via Velero or ArgoCD ApplicationSet (EKS/GKE)
- [ ] Platform charter and golden path documentation

---

See [`README.md`](README.md) for project context.
