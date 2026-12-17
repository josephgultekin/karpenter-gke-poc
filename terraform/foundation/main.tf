terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# Only the APIs the rest of this lab needs. disable_on_destroy = false so
# `terraform destroy` on this stack doesn't disable APIs out from under the
# project if other stacks (or you, manually) are still relying on them.
resource "google_project_service" "apis" {
  for_each = toset([
    "compute.googleapis.com",
    "container.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "iam.googleapis.com",
  ])

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_compute_network" "main" {
  name                    = var.name_prefix
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"

  depends_on = [google_project_service.apis]
}

# VPC-native subnet for the GKE Standard cluster, with secondary ranges for
# pod and service IPs.
resource "google_compute_subnetwork" "gke" {
  name          = "${var.name_prefix}-gke"
  network       = google_compute_network.main.id
  region        = var.region
  ip_cidr_range = "10.10.0.0/20"

  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = "10.20.0.0/14"
  }

  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = "10.30.0.0/20"
  }
}

# Plain subnet for the self-managed kubeadm VMs.
resource "google_compute_subnetwork" "kubeadm" {
  name          = "${var.name_prefix}-kubeadm"
  network       = google_compute_network.main.id
  region        = var.region
  ip_cidr_range = "10.40.0.0/24"
}

# SSH, scoped to the operator's current IP only.
resource "google_compute_firewall" "allow_ssh" {
  name    = "${var.name_prefix}-allow-ssh"
  network = google_compute_network.main.id

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["${var.operator_ip}/32"]
  target_tags   = ["kubeadm"]
}

# kubeadm API server, scoped to the operator's current IP only. (The GKE
# cluster's API server access is controlled separately via
# master_authorized_networks on the cluster resource itself, not a VPC
# firewall rule.)
resource "google_compute_firewall" "allow_k8s_api" {
  name    = "${var.name_prefix}-allow-k8s-api"
  network = google_compute_network.main.id

  allow {
    protocol = "tcp"
    ports    = ["6443"]
  }

  source_ranges = ["${var.operator_ip}/32"]
  target_tags   = ["kubeadm-control-plane"]
}

# Wide-open internal traffic between the two subnets (plus the GKE pod
# range) so that whatever CNI/overlay gets installed on the kubeadm cluster
# -- Calico (BGP/VXLAN), Cilium (VXLAN/Geneve), etc. -- doesn't need a new
# firewall rule per protocol.
resource "google_compute_firewall" "allow_internal" {
  name    = "${var.name_prefix}-allow-internal"
  network = google_compute_network.main.id

  allow {
    protocol = "all"
  }

  source_ranges = [
    google_compute_subnetwork.gke.ip_cidr_range,
    [for r in google_compute_subnetwork.gke.secondary_ip_range : r.ip_cidr_range if r.range_name == "pods"][0],
    google_compute_subnetwork.kubeadm.ip_cidr_range,
  ]
}
