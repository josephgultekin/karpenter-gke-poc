variable "project_id" {
  type    = string
  default = "sage-bonus-517023-v8"
}

variable "zone" {
  type    = string
  default = "us-central1-a"
}

variable "name_prefix" {
  type    = string
  default = "karpenter-gke-poc"
}

variable "control_plane_machine_type" {
  description = "kubeadm's own preflight checks want >= 2 vCPU / ~1.7GB RAM for the control plane; e2-medium (2 vCPU/4GB) is the practical minimum."
  type        = string
  default     = "e2-medium"
}

variable "worker_machine_type" {
  type    = string
  default = "e2-small"
}

variable "worker_count" {
  type    = number
  default = 2
}

variable "spot" {
  description = "Use Spot VMs for all kubeadm nodes. Nothing here is stateful beyond the lab itself, so losing a node to preemption just means re-running the bootstrap scripts."
  type        = bool
  default     = true
}

variable "image_project" {
  type    = string
  default = "ubuntu-os-cloud"
}

variable "image_family" {
  type    = string
  default = "ubuntu-2404-lts-amd64"
}
