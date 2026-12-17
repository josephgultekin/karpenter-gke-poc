output "control_plane_external_ip" {
  value = google_compute_instance.control_plane.network_interface[0].access_config[0].nat_ip
}

output "control_plane_internal_ip" {
  value = google_compute_instance.control_plane.network_interface[0].network_ip
}

output "worker_external_ips" {
  value = [for w in google_compute_instance.worker : w.network_interface[0].access_config[0].nat_ip]
}

output "worker_internal_ips" {
  value = [for w in google_compute_instance.worker : w.network_interface[0].network_ip]
}

output "ssh_control_plane_command" {
  value = "gcloud compute ssh ${google_compute_instance.control_plane.name} --zone ${var.zone}"
}

output "ssh_worker_commands" {
  value = [for w in google_compute_instance.worker : "gcloud compute ssh ${w.name} --zone ${var.zone}"]
}
