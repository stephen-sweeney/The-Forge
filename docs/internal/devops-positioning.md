# Governed AI Infrastructure — Revised Positioning Plan
### Addressing the Gaps. Building the Proof.

---

## What Changed From Version 1

The original plan got the narrative architecture right. This revision operationalizes it.
The four critical gaps were: **tooling specificity**, **cloud portability**, **CI/CD absence**,
and **seniority anchoring**. Everything below is designed to close those gaps with concrete,
executable steps — not additional frameworks.

---

## Target Role Precision

Stop using "DevOps" as the target. Name the actual roles.

### Primary target
**Staff Platform Engineer** or **Senior Platform Engineer** at a company building
AI-native infrastructure, operating at scale, or standing up internal developer platforms.

### Secondary target
**AI Infrastructure Engineer** or **MLOps Engineer** at an organization deploying
or governing LLM-based systems.

### Why this matters
These roles have different hiring bars, different tooling expectations, and different
cultural fits than traditional DevOps/SRE. Your governance thesis is *additive* for
Platform Engineering and AI Infrastructure. It is *irrelevant noise* for a traditional
SRE role where the hiring manager cares about MTTR, on-call rotations, and SLO ownership.

Narrow the target. Sharpen the signal.

---

## The Tooling Stack You Must Be Able to Name (and Operate)

Every artifact you produce should name the actual tools in use and briefly explain
the selection rationale. Abstractions without implementation names read as inexperience.

### GitOps
- **ArgoCD** — the industry-dominant choice; most enterprises are on this
- Alternative: **Flux** — lighter, pull-based, preferred in some cloud-native shops
- Pick one. Install it. Use it for everything in the cluster. Document why you chose it.

### Observability (the full stack)
- **Prometheus** — metrics collection; this is non-negotiable table stakes
- **Grafana** — dashboards; you need screenshots of *your actual dashboards*
- **Loki** — log aggregation; pairs with Grafana, lightweight, k8s-native
- **Alertmanager** — alerting rules and routing; this is where on-call behavior lives
- **OpenTelemetry** — instrumentation standard for distributed tracing; increasingly required

Install the kube-prometheus-stack Helm chart. This gives you Prometheus, Grafana,
and Alertmanager in one deployment. Document the installation, the configuration
decisions, and what you chose to alert on and why.

### Policy Enforcement (this is critical for your governance story)
- **Kyverno** — Kubernetes-native policy engine, easier to reason about than OPA
- **OPA/Gatekeeper** — the older standard; more powerful, steeper learning curve
- **Install Kyverno first.** Write real policies. Enforce them. Document what they prevent.

Then write a single document titled:
*"Where Kyverno Ends and Governed Autonomy Begins"*

This document is your governance differentiator. It explains what existing policy
engines do well (admission control, resource validation, static rules) and what your
governance model addresses that they cannot (probabilistic intent, composition tracing,
cross-session agency, human escalation for ambiguous actions). You are not reinventing
the wheel. You are adding the wheel to a vehicle that does not yet have one.

### Certificate and Secret Management
- **cert-manager** — automatic TLS certificate management; every production cluster uses this
- **external-secrets operator** — pulls secrets from external stores (Vault, AWS SSM, etc.)
- **HashiCorp Vault** — if you want to go deeper on secrets; worth at least a documented eval

### Ingress
- **ingress-nginx** — the default; widely used, well-documented
- Alternative: **Traefik** — more native k8s feel, good middleware model

### Package Management
- **Helm** — you must be fluent here; write at least one chart, not just consume them
- **Helmfile** — manages multiple Helm releases declaratively; pairs with GitOps

### CI/CD (currently absent from your plan — this must be added)
- **GitHub Actions** — your primary pipeline; this is where builds, tests, and promotion live
- **Tekton** — Kubernetes-native pipelines; worth knowing, especially for AI workloads
- Target: a working pipeline that builds a container image, pushes it to a registry,
  and triggers an ArgoCD sync to deploy it to the cluster

---

## The Cloud Bridge — Non-Negotiable

Your homelab is interesting. It is not sufficient. You need evidence that the skills
transfer to managed cloud Kubernetes.

### Minimum viable cloud bridge

**Option A: Cloud worker node (hybrid topology)**
Add a single cloud VM (AWS EC2 t3.small or GCP e2-micro) as a Kubernetes worker node
that joins the homelab cluster. This creates a genuine hybrid topology and proves you can
operate across boundaries. Document the networking, the trust model, and the security
boundaries.

**Option B: Managed cluster federation**
Stand up a minimal EKS or GKE cluster (single node, smallest available). Connect it to
ArgoCD running on the homelab. Deploy a workload to both clusters from a single GitOps repo.
This demonstrates multi-cluster management, which is the actual skill most Staff-level
platform roles require.

**Option C: Cloud-native backend integration**
Use AWS S3 or GCS as the backup target for Velero (cluster backup tool). Use AWS SSM
Parameter Store or GCP Secret Manager as the backend for external-secrets. This costs
almost nothing and proves you can integrate cloud-native services with on-premise infrastructure.

**Recommendation:** Do Option C immediately (days 1–7). It costs under $5/month.
Plan Option B for Phase 2. It directly addresses the most common hiring manager concern.

### Why this matters
Most of the clusters you will be hired to operate run on EKS, GKE, or AKS. Hiring managers
need to believe the skills transfer. A single documented cloud integration removes that doubt.

---

## CI/CD: The Missing Pillar

This is table stakes for DevOps and Platform Engineering roles. It is conspicuously absent.

### What to build

**Pipeline 1: Container image build and publish**
- Trigger: push to main branch of a demo app repo
- Steps: lint → test → build container → push to GitHub Container Registry (GHCR)
- Tool: GitHub Actions

**Pipeline 2: GitOps deployment promotion**
- Trigger: new image tag in GHCR
- Steps: update Helm values file with new tag → commit → ArgoCD detects drift → syncs cluster
- This is the standard GitOps promotion pattern used in production

**Pipeline 3: Infrastructure validation**
- Trigger: PR against cluster manifests
- Steps: helm lint → kubeval or kubeconform → dry-run apply → policy check (Kyverno)
- This is platform engineering, not just application deployment

### Document everything
- Why GitHub Actions over Jenkins or Tekton for this use case
- What the promotion gate does and does not enforce
- Where manual approval is required and why

---

## On-Call Framing: You Are Operating This Cluster

The plan described a lab you built. The revised framing is: this is a system you operate.

### What to change

Set up Alertmanager to route to **PagerDuty** (free tier) or **ntfy** (self-hosted, free).
This means alerts from your cluster actually page you on your phone. This is not theater.
It creates real operational experience: you will be woken up by a misconfigured alert,
you will tune it, you will learn what good alerting feels like.

### What to document
- Your alerting philosophy (what deserves a page vs. a warning vs. silence)
- The SLO you defined for each service running on the cluster
- At least two real incidents with postmortem notes
- Your on-call decision log: what you changed, why, what you learned

### Specific SLOs to define
Define these for the governance demo service:
- Availability: 99.5% over a rolling 7-day window
- Latency: p95 policy evaluation response < 500ms
- Error budget: define it, track it in Grafana, document when you burned it

Even on a homelab this is credible and memorable. It shows you think in reliability contracts.

---

## Linux Visibility

Your 30-year Apple background is the largest positioning risk. You need Linux to appear
native in the artifacts, not as a layer you work around.

### What to surface explicitly
- Your shell environment (zsh/bash, dotfiles, aliases)
- Your preferred text editor on Linux nodes (vim/neovim assumed; document your config)
- How you manage SSH access to cluster nodes
- Your scripting language of choice for automation (bash? Python? Go?)
- Any systemd service management you've done

### Concrete additions to the artifact set
- `bootstrap-node.sh` — the actual script you used to provision each node
- `.bashrc` / `.zshrc` for cluster nodes — document the environment
- A short post: *"What Linux Looks Like When You've Spent 30 Years on Darwin"*
  This frames the crossover honestly and shows self-awareness about the gap,
  which is more credible than pretending the gap does not exist.

---

## The Aviation Thread: Get More Specific

"Aviation software" needs to become a concrete credential in the narrative.

### Questions to answer in writing
- What systems were you responsible for?
- Were traceability requirements formal (DO-178C, FAA, RTCA, company QMS)?
- Did you write or review software requirements documentation?
- Did you participate in certification testing, hazard analysis, or failure mode reviews?

### If there is formal safety certification background
This is a significant credential in any domain requiring operational rigor.
DO-178C traceability requirements (every requirement traced to test, every test
result recorded, every change reviewed) maps directly to the evidence model in
your governance architecture. Say this explicitly. Most platform engineers have
never operated in a certified safety context. This is a genuine differentiator.

### The framing sentence to add
*"Aviation-grade software taught me that traceability is not a documentation exercise.
It is the mechanism by which authority is assigned, exercised, and audited.
That is precisely what AI governance requires and what Kubernetes policy engines alone cannot provide."*

---

## Positioning Governance Against the Existing Ecosystem

The document you need to write:

### Title
*"Where Kyverno Ends and Governed Autonomy Begins"*

### Structure
**What Kyverno does well**
- Admission control: validates and mutates Kubernetes resources on creation
- Policy enforcement: enforces resource constraints, naming conventions, label requirements
- Static rules: deterministic decisions on deterministic inputs

**What Kyverno cannot do**
- Reason about *intent*, only structure
- Evaluate *composition* of actions across a session
- Implement *probabilistic risk scoring* on proposed actions
- Support *human-in-the-loop escalation* as a first-class primitive
- Trace the *provenance chain* of an AI-generated action back to an original prompt

**Where SwiftVector and the governance control plane begin**
- Actions are evaluated against declared intent, not just structural validity
- Composition across a session is tracked to detect scope creep
- Evidence is stored per action with full provenance chain
- Human escalation is a policy outcome, not an exception path

This document makes you look like someone who understands the existing ecosystem
deeply enough to know what it cannot do — and who has built something that addresses
those limits. That is a senior engineering posture.

---

## Seniority Anchoring

Every artifact, every post, every outreach message should imply **Staff Engineer** level.

### What Staff-level implies
- You make decisions that affect multiple teams or systems
- You can explain *why* not just *what* (ADRs are your proof mechanism)
- You write documents that create organizational alignment
- You have a point of view, not just a skill set

### Specific language shifts

| Junior framing | Staff framing |
|---|---|
| "I installed ArgoCD" | "I adopted ArgoCD as the GitOps operator and documented the promotion model for the platform" |
| "I set up monitoring" | "I defined the observability contract for the platform: what gets measured, what pages, what gets logged, and why" |
| "I built a governance demo" | "I designed a governed action model and implemented it as a working control plane with policy evaluation, evidence capture, and human escalation" |
| "I'm exploring platform engineering" | "I'm returning to infrastructure through the specific problem of governing autonomous AI systems" |

---

## The Spatial Thinking Angle — Your Most Underused Asset

This is currently absent from the plan. It is your most memorable differentiator.

### The ISR-to-Observability mapping
You already have this:
- Intelligence → Traces (what happened, reconstructed after the fact)
- Surveillance → Metrics (continuous monitoring of known indicators)
- Reconnaissance → Logs (active investigation of unknown territory)

This is a genuine conceptual contribution. Most observability engineers cannot articulate
the epistemological differences between these three data types. You can, and you have a
lived operational analogy for each.

### Where to publish it
- A standalone essay: *"What ISR Taught Me About Observability"*
- A section in the governance position paper
- The macsweeney.tech Intelligence page (this is precisely the content that page is for)

### The 19D operational doctrine framing
"If you're shooting, you're losing" applied to platform engineering:
*"If your system is generating incidents, your observability has already failed.
The goal is to see the degradation before the customer does — to hold the terrain
before you need to fight for it."*

This is memorable. Use it.

---

## Credential to Pursue: CKA

The **Certified Kubernetes Administrator (CKA)** from the Linux Foundation is the
industry-standard credential for platform engineering and DevOps roles.

- It validates actual operational Kubernetes knowledge, not just theory
- It is the first thing many hiring managers check when screening non-traditional candidates
- It closes the "can this person actually operate a cluster" question before it is asked
- The exam is hands-on, terminal-based — it will force you to get fluent with `kubectl`
  under time pressure, which is the right kind of practice

### Timeline recommendation
- Study: 6–8 weeks of deliberate practice alongside lab work
- Exam: end of Phase 2 (around day 60)
- This gives you a credential to include in outreach during Phase 3

### Supporting study
- **killer.sh** — the best CKA practice environment
- **Kubernetes the Hard Way** (Kelsey Hightower) — even just reading this improves your mental model
- **k8s.io/docs** — the exam is open-book with access to official docs; learn to navigate them fast

---

## The Revised 90-Day Roadmap

### Phase 1: Foundation + Cloud Bridge (Days 1–30)

**Build**
- Finalize and document node inventory, topology, and bill of materials
- Install ArgoCD and commit all cluster state to a GitOps repo
- Install kube-prometheus-stack (Prometheus + Grafana + Alertmanager)
- Install cert-manager and configure TLS for internal services
- Install Loki for log aggregation
- Connect Alertmanager to PagerDuty or ntfy — get real alerts on your phone
- Set up S3 or GCS as Velero backup target (cloud bridge, Option C)
- Install Kyverno and write your first three policies

**Write**
- `README.md` with full thesis visible from day one
- `cluster-overview.md` with named tools and selection rationale
- `why-this-lab-exists.md`
- ADR: Why ArgoCD over Flux
- ADR: Why Kyverno before custom governance
- ADR: Why Mac minis, and where cloud extends this
- Short article: *"Why I Built a Six-Node Mac Mini Kubernetes Lab"*

**Publish**
- Public repo with working documentation scaffold
- One LinkedIn post introducing the lab with the governance thesis visible
- One website page summarizing the mission

**Success criteria**
- Real alerts are firing (and being tuned)
- Cloud backup target is operational
- Three Kyverno policies are enforced and documented
- Governance thesis is visible from day one, not deferred to Phase 3

---

### Phase 2: Platform Maturity + CI/CD + Cloud Expansion (Days 31–60)

**Build**
- GitHub Actions pipeline: build → push to GHCR → ArgoCD sync
- Add second pipeline: PR validation with helm lint and Kyverno dry-run
- Stand up EKS or GKE minimal cluster (Option B cloud bridge)
- Configure ArgoCD ApplicationSet for multi-cluster management
- Deploy same workload to homelab and cloud cluster from single GitOps repo
- Define and track SLOs for governance demo service in Grafana
- Conduct and document first failure drill (node drain, node failure, service outage)
- Begin CKA study and practice

**Write**
- `observability.md` — the full stack, what each layer does, what it does not do
- `ci-cd-pipeline.md` — the pipeline design and promotion model
- `slo-model.md` — what is measured, what pages, what the error budget is
- `node-replacement.md` runbook
- `upgrade.md` runbook
- Article: *"What Building This Lab Taught Me About Platform Engineering"*
- Article: *"What ISR Taught Me About Observability"*

**Publish**
- Dashboard screenshots (real, live data)
- LinkedIn post on CI/CD pipeline and promotion model
- Website operations page
- GitHub showing consistent commit history and operational progression

**Success criteria**
- CI/CD pipeline is live and documented
- Multi-cluster deployment is working
- SLOs are defined and tracked
- CKA exam scheduled

**Take CKA exam: end of Phase 2**

---

### Phase 3: Governance Layer + Outreach (Days 61–90)

**Build**
- Governed action demo with full sequence: propose → evaluate → allow/deny/escalate
- Policy model against concrete scenarios (3 scenario types documented)
- Evidence schema with real audit log examples
- Human-in-the-loop escalation flow with working approval step
- SwiftVector integration or reference implementation connecting to the cluster

**Write**
- `governance-control-plane.md`
- `policy-model.md`
- `evidence-schema.md`
- Position paper: *"Where Kyverno Ends and Governed Autonomy Begins"*
- Article: *"Agents Propose, Platforms Enforce"*
- Article: *"Why AI Governance Converges with Platform Engineering"*

**Publish**
- Demo walkthrough (video or detailed step-by-step with screenshots)
- Website governance page
- LinkedIn thread on governed autonomy and control planes
- Targeted outreach begins with portfolio link

**Success criteria**
- Governance demo is concrete, not abstract
- Position paper situates the thesis against existing ecosystem
- CKA credential in hand
- Outreach messages go out with a portfolio worth linking to

---

## Your Brother: How to Use This Resource

Your brother is a director-level leader who oversees DevOps teams. That is not a
general sounding board. That is a specific asset with a specific highest-value use.

### What he can give you that no one else can

**Ground truth on what his teams actually struggle with**
The gap between what portfolio projects demonstrate and what teams need day-to-day
is often large. He can close that gap in a single conversation. Ask him:
*"What does your team spend time on that they hate? What breaks repeatedly? What do new
hires consistently underestimate?"* These are your essay topics and your ADR subjects.

**A read on where the hiring bar actually sits**
The seniority anchoring problem is real. Ask him directly:
*"If my portfolio lands in your inbox, what level do you read it as? What would
make you read it as Staff instead of Senior? What would make you pass it to a Director?"*

**Industry signal on tooling choices**
Ask him what his teams are actually running. If his clusters are on EKS with Flux,
that changes your tool priority. If they're mid-migration from Jenkins to GitHub Actions,
that's a context where your CI/CD artifacts are immediately legible.

### The specific ask: after Phase 1 is complete

Do not approach him with the plan. Approach him with the artifact.

After Phase 1 (around day 30), send him:
1. The GitHub repo link with README visible
2. One architecture diagram
3. One ADR
4. A single paragraph: *"This is what I'm building and why. I'd value your read
   on whether the framing resonates with how you think about platform engineering,
   and whether there's anything obvious missing from the evidence I'm building."*

That is a professional ask between peers. It does not put him in the position of
coaching a family member through a career change. It respects his expertise by giving
him something real to respond to.

### The deeper ask: after Phase 2 is complete

By day 60 you have: a working cluster, CI/CD, observability, SLOs, a cloud bridge,
a multi-cluster deployment, and a CKA credential. At that point you can ask:

*"Would you be willing to do a portfolio review the way you'd review a candidate?
I want the honest read, not the encouraging one."*

And: *"Is there a real problem your team has that this cluster could be used to prototype
a solution for? I'm looking for a use case that isn't synthetic."*

That second ask is the highest-value one. If he says yes, you have a real stakeholder
with a real problem, which is the most credible evidence any portfolio can contain.

### What not to do

Do not ask him to advocate for you with his organization before the portfolio is ready.
Do not ask for a referral before he has reviewed the work. Do not make this feel like
a favor he owes you. Make it feel like a peer review he'll find interesting to give.

The goal of the Phase 1 approach is: he forwards the GitHub link to someone on his team
without being asked. That happens when the work speaks clearly enough that sharing it
feels natural, not obligatory.

---

## Revised Signature Assets

The original three remain. Two additions are required.

**1. Mac Mini Kubernetes Lab**
Proof that you built and operate real infrastructure. Now includes named tools,
real observability, real alerts, and documented SLOs.

**2. CI/CD Pipeline**
Proof that you can handle software delivery, not just cluster administration.

**3. Cloud Bridge**
Proof that the skills transfer beyond the homelab.

**4. Governed Action Demo + Position Paper**
Proof that your governance thesis has practical implementation value and situates
itself correctly against the existing ecosystem.

**5. Technical Case Study Series**
Proof that you can explain, architect, and lead through writing. Now includes
the ISR-to-observability essay, the aviation-to-governance essay, and the
Kyverno comparison paper.

---

## The Outreach Message (Revised)

The original was good. This version adds the cloud work and the credential.

> Hi [Name] — I've been building a six-node Kubernetes homelab focused on governed
> AI infrastructure: GitOps-managed, observable with Prometheus/Grafana/Loki, CI/CD
> through GitHub Actions, and extended with a cloud cluster for multi-cluster management.
> The core thesis is a governed action model for AI-assisted operations — policy
> evaluation, evidence capture, and human escalation as a control plane layer.
> My background is in Linux infrastructure, iOS, and aviation software. I recently
> passed the CKA. Sharing in case this is relevant to your team's work around platform
> engineering or AI infrastructure.

That message passes three tests: it names real tools, it demonstrates real range
(homelab to cloud), and it closes a credential gap before it can become an objection.

---

## The One Thing That Must Happen First

Before any of the above:

**Make the governance thesis visible in the README on day one.**

Not after the governance layer is built. Now. Write a section called *"Where This Is Going"*
that describes the governed action model, the evidence schema, and the human escalation
design — even before the code exists to support it.

This does two things. It makes the thesis legible to anyone who finds the repo in Phase 1.
And it commits you publicly to building it, which is its own form of accountability.

The cluster without the thesis is a homelab.
The thesis without the cluster is a blog post.
Both together, built in public over 90 days, is a portfolio.
