output "server_public_ip" {
  description = "Fixed IP of the server. Point Cloudflare here."
  value       = google_compute_address.server.address
}

output "server_private_ip" {
  value = google_compute_instance.server.network_interface[0].network_ip
}

output "agent_public_ips" {
  value = google_compute_instance.agent[*].network_interface[0].access_config[0].nat_ip
}

output "ssh_user" {
  value = var.ssh_user
}
