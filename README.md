# karpenter-gke-poc

A hands-on lab for Kubernetes **networking** (Calico, vanilla Cilium, GKE's own
CNI/Dataplane V2), **security** (NetworkPolicy, Pod Security Admission, RBAC,
admission control, Workload Identity), and **autoscaling** (GKE Cluster
Autoscaler, Node Auto-Provisioning, the community
[`cloudpilot-ai/karpenter-provider-gcp`](https://github.com/cloudpilot-ai/karpenter-provider-gcp),
and HPA/VPA) -- all against GCP project `sage-bonus-517023-v8`
(`us-central1-a`).

## ⚠️ Cost notes (90-day free-trial account)

- Everything here is billable the moment it's `apply`'d. Run `task down:all`
  (or `./scripts/teardown-all.sh`) when you're done for the day.
- `task cost:reminder` lists every GKE cluster, Compute instance, and
  forwarding rule currently running in the project -- run it if you're ever
  unsure what's live.
- Rough on-demand pricing in `us-central1` (Spot is typically 60-90% cheaper;
  both stacks default to Spot):
  - `e2-medium` (GKE node, kubeadm control plane): ~$0.034/hr on-demand, ~$0.010/hr Spot
  - `e2-small` (kubeadm workers): ~$0.017/hr on-demand, ~$0.005/hr Spot
  - GKE cluster management fee: $0 -- one zonal cluster per billing account
    is covered by GCP's free tier (this is why the GKE stack here is zonal,
    not regional)
  - No Cloud NAT / private cluster anywhere in this repo (those add an
    hourly charge) -- both the GKE API server and the kubeadm VMs use
    public endpoints locked down to your current IP instead.
- Check actual spend in the GCP Console → Billing, not just this estimate.

## Prerequisites

- [devbox](https://www.jetify.com/devbox) -- run `devbox shell` from the repo
  root to get `gcloud` (with the `gke-gcloud-auth-plugin`), `kubectl`,
  `kubectx`, `helm`, `kustomize`, `k9s`, `go-task`, `jq`, `yq`, and `gum` on
  your `PATH`.
- [Terraform](https://developer.hashicorp.com/terraform) >= 1.5 (installed
  separately, e.g. via Homebrew -- not part of the devbox shell).
- `gcloud auth login` done once, interactively (`task gcp:auth`, or run the
  command yourself).

## Repo layout

```
terraform/
  foundation/      VPC, two subnets (gke + kubeadm), firewall rules, enabled
                    APIs. Apply this first -- everything else reads its
                    outputs via a terraform_remote_state data source.
  gke-standard/     One zonal GKE Standard cluster, one Spot node pool
                    (e2-medium by default). datapath_provider is a variable
                    so the networking lab can flip on Dataplane V2 later
                    without rewriting the module.
  kubeadm-gce/      1 control-plane + 2 worker Spot VMs (plain Ubuntu, no
                    Kubernetes installed yet) for hands-on kubeadm + CNI
                    experiments. VM creation only -- kubeadm bootstrap and
                    CNI installs are deliberately kept out of Terraform so
                    swapping CNIs doesn't mean recreating VMs.
clusters/
  gke-standard/{networking,security,autoscaling}/   lab manifests (empty for now)
  kubeadm-gce/{bootstrap,cni}/                       kubeadm scripts + CNI manifests (empty for now)
scripts/teardown-all.sh   destroys all three Terraform stacks in the right order
```

Each `terraform/*/` stack keeps its state **locally** (gitignored) -- this is
a solo PoC, no remote backend needed.

## Quickstart

```sh
devbox shell          # once per terminal session
task gcp:auth         # once, interactively

task foundation:plan  # review before applying anything billable
task foundation:apply

task gke:plan
task gke:apply
task gke:creds        # points kubectl at the new cluster
task gke:nodes

task kubeadm:plan
task kubeadm:apply
task kubeadm:ssh-cp   # SSH into the control-plane VM to start kubeadm init

task cost:reminder    # sanity-check what's running
task down:all         # tear everything down when done
```

## Current status / what's next

This repo currently has the **foundation only**: Terraform for the VPC and
both clusters' infrastructure, plus Taskfile lifecycle commands. The lab
content itself is follow-up work, tracked as empty placeholder directories
under `clusters/`:

- Installing and comparing Calico / vanilla Cilium / Flannel on the kubeadm
  cluster (`clusters/kubeadm-gce/bootstrap/`, `clusters/kubeadm-gce/cni/`).
- Toggling Dataplane V2 / Hubble on the GKE cluster
  (`clusters/gke-standard/networking/`).
- NetworkPolicy, Pod Security Admission, RBAC, Gatekeeper/Kyverno, Workload
  Identity exercises (`clusters/gke-standard/security/`).
- Cluster Autoscaler vs. Node Auto-Provisioning vs.
  `karpenter-provider-gcp` vs. HPA/VPA, plus a load-generator workload to
  trigger scaling (`clusters/gke-standard/autoscaling/`).
- Private cluster / Cloud NAT as an optional, clearly cost-flagged stretch
  exercise.
