#!/usr/bin/env bash
# bootstrap-node.sh — The Forge node provisioning script
#
# Usage: ./bootstrap-node.sh <hostname> <role>
#   hostname: k3s-ctrl-01, k3s-worker-01, etc.
#   role:     server | agent
#
# Prerequisites:
#   - Ubuntu 22.04 LTS installed
#   - SSH access configured
#   - Static IP assigned (see docs/architecture/network-topology.md)
#
# This script:
#   1. Updates system packages
#   2. Configures hostname and timezone
#   3. Installs K3s in the specified role
#   4. Configures node labels and taints
#   5. Verifies node health
#
# Status: Stub — to be completed during Phase 1.

set -euo pipefail

HOSTNAME="${1:?Usage: $0 <hostname> <role>}"
ROLE="${2:?Usage: $0 <hostname> <role>}"

echo "=== The Forge · Node Bootstrap ==="
echo "Hostname: ${HOSTNAME}"
echo "Role:     ${ROLE}"
echo ""
echo "TODO: Implement bootstrap procedure"
echo "See docs/operations/bootstrap.md for the full runbook."
