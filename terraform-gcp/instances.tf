# Shared secret that lets agents join the server
resource "random_password" "k3s_token" {
  length  = 48
  special = false
}

# k3s server (control plane). One node, no HA.
resource "google_compute_instance" "server" {
  name                      = "${var.cluster_name}-server"
  machine_type              = var.machine_type
  tags                      = [var.cluster_name]
  allow_stopping_for_update = true

  boot_disk {
    initialize_params {
      image = "rocky-linux-cloud/rocky-linux-9"
      size  = var.disk_size
      type  = "pd-balanced"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.this.id

    access_config {
      nat_ip = google_compute_address.server.address
    }
  }

  service_account {
    email  = google_service_account.nodes.email
    scopes = ["cloud-platform"] # real limits come from the IAM role in iam.tf
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${var.ssh_public_key}"
    startup-script = templatefile("${path.module}/startup/server.sh.tpl", {
      k3s_token = random_password.k3s_token.result
      public_ip = google_compute_address.server.address
      node_name = "${var.cluster_name}-server"
    })
  }
}

# k3s agents (workers)
resource "google_compute_instance" "agent" {
  count = var.agent_count

  name                      = "${var.cluster_name}-agent-${count.index + 1}"
  machine_type              = var.machine_type
  tags                      = [var.cluster_name]
  allow_stopping_for_update = true

  boot_disk {
    initialize_params {
      image = "rocky-linux-cloud/rocky-linux-9"
      size  = var.disk_size
      type  = "pd-balanced"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.this.id

    # Temporary public IP, needed to download packages and images
    access_config {}
  }

  service_account {
    email  = google_service_account.nodes.email
    scopes = ["cloud-platform"] # real limits come from the IAM role in iam.tf
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${var.ssh_public_key}"
    startup-script = templatefile("${path.module}/startup/agent.sh.tpl", {
      k3s_token         = random_password.k3s_token.result
      server_private_ip = google_compute_instance.server.network_interface[0].network_ip
      node_name         = "${var.cluster_name}-agent-${count.index + 1}"
    })
  }
}
