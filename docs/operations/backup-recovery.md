# Backup and Recovery

**Status:** Draft
**The Forge — Governed AI Infrastructure Platform**

What is backed up, where, and how to restore.

---

## Purpose

This document describes the backup strategy for The Forge: what data is
backed up, the backup targets (Velero → S3/GCS), the backup schedule,
retention policy, and restoration procedures.

---

## Backup Targets

| Data | Tool | Destination | Schedule |
|---|---|---|---|
| Cluster state (etcd) | Velero | Cloud object storage (S3/GCS) | Daily |
| Persistent volumes | Velero + Longhorn snapshots | Cloud object storage | Daily |
| Evidence records | MinIO replication | Cloud object storage | Continuous |
| GitOps manifests | Git (GitHub) | Inherently backed up | On commit |

---

## Content

*Velero configuration, restoration procedures, and backup verification
steps to be documented during Phase 1.*

---

## Related Documents

- [`../architecture/cluster-overview.md`](../architecture/cluster-overview.md) — what runs where
- [`../decisions/0001-why-mac-mini-cluster.md`](../decisions/0001-why-mac-mini-cluster.md) — hardware context
