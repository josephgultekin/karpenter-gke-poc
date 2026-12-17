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

data "terraform_remote_state" "foundation" {
  backend = "local"
  config = {
    path = "../foundation/terraform.tfstate"
  }
}

# Zonal (not regional) cluster: GCP's free-tier cluster-management-fee
# waiver only covers one zonal cluster per billing account, and a single
# control plane is all a PoC needs.
resource "google_container_cluster" "primary" {
  name     = "${var.name_prefix}-gke"
  location = var.zone

  network    = data.terraform_remote_state.foundation.outputs.network_self_link
  subnetwork = data.terraform_remote_state.foundation.outputs.gke_subnet_self_link

  networking_mode   = "VPC_NATIVE"
  datapath_provider = var.datapath_provider

  ip_allocation_policy {
    cluster_secondary_range_name  = data.terraform_remote_state.foundation.outputs.gke_pods_range_name
    services_secondary_range_name = data.terraform_remote_state.foundation.outputs.gke_services_range_name
  }

  # Public endpoint, but locked to the operator's IP -- avoids the cost of a
  # private cluster's Cloud NAT while still not leaving the API server open
  # to the internet.
  master_authorized_networks_config {
    cidr_blocks {
      cidr_block   = "${var.operator_ip}/32"
      display_name = "operator"
    }
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  release_channel {
    channel = "REGULAR"
  }

  # Created and immediately emptied in favor of the managed node pool below
  # -- this is the standard way to avoid an unwanted, unconfigurable default
  # pool while still satisfying the API's "at least one node pool at create
  # time" requirement.
  remove_default_node_pool = true
  initial_node_count       = 1

  deletion_protection = false
}

resource "google_container_node_pool" "default" {
  name     = "default-pool"
  project  = var.project_id
  cluster  = google_container_cluster.primary.name
  location = var.zone

  node_count = var.initial_node_count

  autoscaling {
    min_node_count = var.min_node_count
    max_node_count = var.max_node_count
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }

  node_config {
    machine_type = var.machine_type
    spot         = var.spot

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform",
    ]

    workload_metadata_config {
      mode = "GKE_METADATA"
    }
  }
}
