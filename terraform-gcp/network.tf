resource "google_compute_network" "this" {
  name                    = "${var.cluster_name}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "this" {
  name          = "${var.cluster_name}-subnet"
  network       = google_compute_network.this.id
  ip_cidr_range = var.subnet_cidr
}

# SSH and the k3s API: your IP only
resource "google_compute_firewall" "admin" {
  name          = "${var.cluster_name}-admin"
  network       = google_compute_network.this.id
  source_ranges = [var.ssh_allowed_cidr]
  target_tags   = [var.cluster_name]

  allow {
    protocol = "tcp"
    ports    = ["22", "6443"]
  }
}

# Website traffic: open to everyone
resource "google_compute_firewall" "web" {
  name          = "${var.cluster_name}-web"
  network       = google_compute_network.this.id
  source_ranges = ["0.0.0.0/0"]
  target_tags   = [var.cluster_name]

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }
}

# Nodes talking to each other
resource "google_compute_firewall" "internal" {
  name          = "${var.cluster_name}-internal"
  network       = google_compute_network.this.id
  source_ranges = [var.subnet_cidr]
  target_tags   = [var.cluster_name]

  allow {
    protocol = "all"
  }
}

# Fixed public IP for the server, so DNS does not change on restart
resource "google_compute_address" "server" {
  name = "${var.cluster_name}-server-ip"
}
