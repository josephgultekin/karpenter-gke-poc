variable "project_id" {
  description = "GCP project ID"
  type        = string
  default     = "sage-bonus-517023-v8"
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "GCP zone"
  type        = string
  default     = "us-central1-a"
}

variable "name_prefix" {
  description = "Prefix applied to all resource names"
  type        = string
  default     = "karpenter-gke-poc"
}

variable "operator_ip" {
  description = "Public IP (no CIDR suffix) of the operator's machine, used to scope SSH/API-server firewall rules instead of opening them to 0.0.0.0/0"
  type        = string
}
