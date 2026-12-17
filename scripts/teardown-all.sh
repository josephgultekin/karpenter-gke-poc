#!/usr/bin/env bash
# Destroys all three Terraform stacks in reverse dependency order
# (gke-standard and kubeadm-gce reference foundation's state via
# terraform_remote_state, so foundation must go last).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OPERATOR_IP="$(curl -s https://ifconfig.me)"

echo "--- Destroying gke-standard ---"
terraform -chdir="${REPO_ROOT}/terraform/gke-standard" destroy -var="operator_ip=${OPERATOR_IP}" "$@"

echo "--- Destroying kubeadm-gce ---"
terraform -chdir="${REPO_ROOT}/terraform/kubeadm-gce" destroy "$@"

echo "--- Destroying foundation ---"
terraform -chdir="${REPO_ROOT}/terraform/foundation" destroy -var="operator_ip=${OPERATOR_IP}" "$@"

echo "--- Done. Verify nothing is left running: ---"
gcloud container clusters list
gcloud compute instances list
