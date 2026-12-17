variable "project_id" {
  type    = string
  default = "sage-bonus-517023-v8"
}

variable "region" {
  type    = string
  default = "us-central1"
}

variable "zone" {
  type    = string
  default = "us-central1-a"
}

variable "name_prefix" {
  type    = string
  default = "karpenter-gke-poc"
}

variable "operator_ip" {
  description = "Public IP (no CIDR suffix) allowed to reach the GKE control plane"
  type        = string
}

variable "machine_type" {
  description = "Machine type for the default node pool. e2-medium is the practical minimum -- GKE's system DaemonSets (kube-dns, metrics-server, gke-metadata-server, etc.) don't reliably fit on e2-small."
  type        = string
  default     = "e2-medium"
}

variable "spot" {
  description = "Use Spot VMs for the node pool (cheaper, can be preempted)"
  type        = bool
  default     = true
}

variable "initial_node_count" {
  type    = number
  default = 1
}

variable "min_node_count" {
  type    = number
  default = 1
}

variable "max_node_count" {
  type    = number
  default = 3
}

variable "datapath_provider" {
  description = "DATAPATH_PROVIDER_UNSPECIFIED (GKE's default CNI) or ADVANCED_DATAPATH (Dataplane V2 / Cilium-based). Left as a variable so the networking lab can toggle this without rewriting the module."
  type        = string
  default     = "DATAPATH_PROVIDER_UNSPECIFIED"

  validation {
    condition     = contains(["DATAPATH_PROVIDER_UNSPECIFIED", "ADVANCED_DATAPATH"], var.datapath_provider)
    error_message = "datapath_provider must be DATAPATH_PROVIDER_UNSPECIFIED or ADVANCED_DATAPATH."
  }
}
