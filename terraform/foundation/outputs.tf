output "network_name" {
  value = google_compute_network.main.name
}

output "network_self_link" {
  value = google_compute_network.main.self_link
}

output "gke_subnet_name" {
  value = google_compute_subnetwork.gke.name
}

output "gke_subnet_self_link" {
  value = google_compute_subnetwork.gke.self_link
}

output "gke_pods_range_name" {
  value = [for r in google_compute_subnetwork.gke.secondary_ip_range : r.range_name if r.range_name == "pods"][0]
}

output "gke_services_range_name" {
  value = [for r in google_compute_subnetwork.gke.secondary_ip_range : r.range_name if r.range_name == "services"][0]
}

output "kubeadm_subnet_name" {
  value = google_compute_subnetwork.kubeadm.name
}

output "kubeadm_subnet_self_link" {
  value = google_compute_subnetwork.kubeadm.self_link
}

output "operator_ip" {
  value = var.operator_ip
}
