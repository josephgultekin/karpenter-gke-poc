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
  zone    = var.zone
}

data "terraform_remote_state" "foundation" {
  backend = "local"
  config = {
    path = "../foundation/terraform.tfstate"
  }
}

# VM creation only -- kubeadm init/join and CNI installs happen afterwards
# via scripts in clusters/kubeadm-gce/, over SSH, so swapping CNIs later
# doesn't require recreating these VMs.

resource "google_compute_instance" "control_plane" {
  name         = "${var.name_prefix}-cp"
  zone         = var.zone
  machine_type = var.control_plane_machine_type
  tags         = ["kubeadm", "kubeadm-control-plane"]

  boot_disk {
    initialize_params {
      image = "${var.image_project}/${var.image_family}"
      size  = 20
    }
  }

  network_interface {
    subnetwork = data.terraform_remote_state.foundation.outputs.kubeadm_subnet_self_link
    access_config {} # ephemeral public IP -- avoids paying for a NAT gateway
  }

  scheduling {
    preemptible                 = var.spot
    automatic_restart           = var.spot ? false : true
    provisioning_model          = var.spot ? "SPOT" : "STANDARD"
    instance_termination_action = var.spot ? "STOP" : null
  }
}

resource "google_compute_instance" "worker" {
  count        = var.worker_count
  name         = "${var.name_prefix}-worker-${count.index}"
  zone         = var.zone
  machine_type = var.worker_machine_type
  tags         = ["kubeadm", "kubeadm-worker"]

  boot_disk {
    initialize_params {
      image = "${var.image_project}/${var.image_family}"
      size  = 20
    }
  }

  network_interface {
    subnetwork = data.terraform_remote_state.foundation.outputs.kubeadm_subnet_self_link
    access_config {}
  }

  scheduling {
    preemptible                 = var.spot
    automatic_restart           = var.spot ? false : true
    provisioning_model          = var.spot ? "SPOT" : "STANDARD"
    instance_termination_action = var.spot ? "STOP" : null
  }
}
