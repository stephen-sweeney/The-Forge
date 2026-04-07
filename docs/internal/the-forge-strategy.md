# The Forge — Project Strategy
## Name · Site Distribution · Communication

---

## The Project Name

**The Forge**
GitHub: `the-forge`

**Full public title:** The Forge — Governed AI Infrastructure Platform
**Tagline:** A six-node Kubernetes cluster built to run Vigil and WatchStation in production

### Why The Forge

The Forge exists because Vigil and WatchStation needed a serious operational home.
A governed AI system requires real infrastructure — not a laptop running Docker.
Building that infrastructure seriously required platform engineering capability.
That capability is now a second body of work in its own right.

The name earns its meaning from three directions:

**Thermal and acoustic.** Mac Minis were chosen because servers generate heat and
noise that are not viable in a home office. The thermal constraint that shaped
the hardware decision is literal in the name.

**Operational.** A forge is where raw material is worked into something that holds
its shape under pressure. The Forge tests the AgentVector governance thesis under
real operational conditions — not in a demo, but in a continuously operated platform.

**Vocabulary continuity.** The Forge already appears on silicon-lab.html for the
parameter golf work. The name has precedent in the portfolio.

**What The Forge is not:** It is not a jurisdiction. It is not a kernel. It is not
a framework component. It is the infrastructure substrate where those things run.
The naming does not conflict with anything in the AgentVector hierarchy.

GitHub repo URL: `github.com/[username]/the-forge`
Referenced from: agentincommand.ai/forge and macsweeney.tech/Silicon

---

## The Relationship Between The Forge and Vigil

This is the narrative that makes the DevOps positioning coherent:

**Vigil** is the desktop agent jurisdiction of AgentVector — a named composition
of the framework's laws (Boundary, Resource, Authority) applied to desktop AI agents.
It runs on the M4 Pro Mac Mini as the primary edge node.

**WatchStation** is the reference application built on Vigil — governance dashboard,
enforcement layer, observability, approval queue.

**The Forge** is the platform infrastructure that gives Vigil and WatchStation a
production-grade operational home. The cluster provides GitOps deployment, multi-node
resilience, observability infrastructure, and CI/CD pipelines that a single machine
running Docker cannot provide.

The narrative for every platform engineering conversation:

*"I built The Forge because Vigil and WatchStation needed a serious operational
environment. Building it properly required developing platform engineering
capabilities — GitOps, observability, CI/CD, multi-cluster management. Those
capabilities are now a second body of work, and I'm considering roles where
platform engineering is the primary job."*

This bypasses "I'm learning Kubernetes to get a job" entirely. The cluster exists
for a real reason. The DevOps positioning follows from building it seriously.

---

## Do You Need a Third Site?

No. The two sites carry distinct roles and The Forge fits cleanly within them.

**agentincommand.ai/forge** — technical surface
Architecture, operations documentation, governance demo, ADRs, runbooks.
The Forge is where Vigil runs in practice. This section lives next to
agentincommand.ai/vigil and agentincommand.ai/sentinel.

**macsweeney.tech/silicon** — narrative surface
The human story: why the cluster was built, what it's for, the career arc
from iOS to AI governance infrastructure to platform engineering.

---

## Site Distribution Architecture

```
                          THE FORGE
                         (GitHub repo)
                              │
          ┌───────────────────┼───────────────────┐
          │                   │                   │
          ▼                   ▼                   ▼
   macsweeney.tech     agentincommand.ai       LinkedIn
   ─────────────────   ─────────────────    ──────────────
   The narrative         The technical        The signal
   surface               surface              surface
   Silicon page          /forge section       Weekly posts
```

### macsweeney.tech — The Narrative Surface

**Silicon page**
- The Forge as the operational home for Vigil and WatchStation
- The hardware story: why Mac Minis, why the thermal constraint matters
- The career arc connection: iOS → AI governance → platform engineering
- Link to agentincommand.ai/forge for technical documentation
- Link to GitHub for the proof surface

**Writing page**
- "Why I Built a Six-Node Kubernetes Cluster to Run My Own AI Governance System"
- "What ISR Taught Me About Observability"
- "What Aviation Taught Me About Traceability"
- "What Linux Looks Like When You've Spent 30 Years on Darwin"

**Arc page**
Add a final entry: 2025–present: The Forge · Vigil · WatchStation

### agentincommand.ai — The Technical Surface

**New section: `/forge`**

```
agentincommand.ai/forge
├── Overview         — thesis, cluster photo, architecture diagram, GitHub link
├── Architecture     — cluster diagram, network topology, stack overview, ADRs
├── Operations       — runbooks, SLOs, observability dashboards, incident log
└── Governance       — Vigil / WatchStation deployment, governed action demo
```

This section lives alongside `/vigil` and `/sentinel` — The Forge is the
infrastructure that runs both jurisdictions. The connection is explicit in
the overview: "This is where the governance architecture meets operational pressure."

---

## Artifact Distribution Table

| Artifact | GitHub | macsweeney.tech | agentincommand.ai |
|---|---|---|---|
| README | ✓ primary | — | — |
| Architecture diagrams | ✓ source | — | ✓ rendered |
| ADRs | ✓ primary | — | ✓ rendered |
| Runbooks | ✓ primary | — | ✓ rendered |
| Observability screenshots | ✓ source | — | ✓ rendered |
| Governance demo | ✓ source | — | ✓ rendered with narrative |
| Incident log | ✓ primary | — | — |
| Build log essays | ✓ linked | ✓ primary | — |
| Position papers | ✓ linked | ✓ primary | ✓ excerpt + link |
| ISR/Observability essay | — | ✓ primary | ✓ excerpt + link |
| Career narrative | — | ✓ primary | — |

---

## Communication Strategy

### Named Concepts to Establish

Repeat each across at least three surfaces:

| Concept | Where |
|---|---|
| The Forge | GitHub, agentincommand.ai/forge, macsweeney.tech/silicon |
| Vigil (jurisdiction) | agentincommand.ai/vigil, macsweeney.tech, GitHub workloads |
| AgentVector | agentincommand.ai, GitHub, LinkedIn |
| ISR-to-Observability | macsweeney.tech, LinkedIn, GitHub docs |
| "Agents propose, platforms enforce" | GitHub README, LinkedIn, position paper |
| Agency Paradox | All surfaces |

### LinkedIn: Weekly Post Cadence

**Week 1 — Introduction**
"I built The Forge — a six-node Kubernetes cluster — because my AI governance
system (Vigil) needed a production-grade operational home. Here's what that means
and why I built it this way."

**Week 2 — First architecture decision**
ADR summary: why ArgoCD, why Mac Minis, why Kyverno before custom governance.
The reasoning is the content.

**Week 3 — ISR-to-Observability**
The mapping: Intelligence/Traces, Surveillance/Metrics, Reconnaissance/Logs.
This will be the highest-performing post. Post it in week 3, reference it in outreach.

**Week 4 onwards — Build / Operate / Explain rotation**
One of each per three-week cycle.

### Post Format
- First line states the thing — no "excited to share"
- Three to five short paragraphs
- One concrete artifact (diagram, screenshot, repo link)
- One question or invitation at the end
- One or two hashtags maximum: #platformengineering #aigovernance

### GitHub Profile Configuration
- Profile README: one paragraph, Staff level, names The Forge and Vigil, links both sites
- Pin `the-forge` as the featured repo
- Commit consistently: 4–5 commits per week during the 90 days
- Commit messages read like ADR summaries, not `fix stuff`
- Use GitHub Releases to mark Phase milestones

---

## Your Brother: The Specific Ask

After Phase 1 is complete (day 30), send:

Subject: The Forge — would value your read

> [Name] — I've been building a Kubernetes cluster called The Forge as the
> operational substrate for my AI governance system. GitOps with ArgoCD, full
> observability stack, Kyverno policies, cloud backup. The real purpose is giving
> Vigil (my desktop agent governance layer) a production-grade home — but building
> it properly has developed platform engineering capabilities I'm now considering
> as a career direction.
>
> Repo: github.com/[username]/the-forge
>
> Two questions when you have ten minutes:
> 1. Does the framing read at the level I'm targeting (Staff/Senior Platform Engineer)?
> 2. Is there anything you'd immediately look for that isn't here yet?
>
> Not asking for a referral — asking for the honest technical read.

After Phase 2 (day 60), the second ask:
*"Is there a real problem your team has that this cluster could be used to
prototype a solution for?"*

---

## The Outreach Message

> Hi [Name] — I've been building a six-node Kubernetes cluster (The Forge) as the
> operational substrate for Vigil, an AI governance system I'm developing. GitOps
> with ArgoCD, full observability via Prometheus/Grafana/Loki, CI/CD through GitHub
> Actions, extended with a cloud cluster for multi-cluster management. The governance
> layer sits between probabilistic AI and the systems it operates — ensuring AI proposes,
> governance commits, every decision is auditable. My background is in Linux infrastructure,
> iOS, and aviation software. I recently passed the CKA. Sharing in case this is
> relevant to your team's work around platform engineering or AI infrastructure.

---

## The Four Moves — Execute In Order

1. **Create the repo.** `the-forge` on GitHub. README pushed as first commit.
   Thesis visible from day one.

2. **Stub agentincommand.ai/forge.** One paragraph and a GitHub link.
   Same day as the repo goes public.

3. **Post the introduction on LinkedIn.** First line states the thesis.
   Same day the repo goes public.

4. **Tell the narrative correctly every time.** The Forge exists because
   Vigil needed a serious home. Platform engineering capability followed
   from building it properly. That's the story. Stick to it.

---

## The One Thing That Must Not Drift

The naming hierarchy must stay clean:

- **AgentVector** — the framework
- **SwiftVector / RustVector / TSVector** — the kernels
- **Vigil / Sentinel** — the jurisdictions
- **WatchStation / Flightworks Control** — the applications
- **The Forge** — the infrastructure substrate

The Forge is not a jurisdiction. It is not a framework component.
It is the place where the governance architecture runs under operational pressure.
That distinction is what makes the whole narrative coherent.
