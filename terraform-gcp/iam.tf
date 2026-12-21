# Account the VMs run as. It can read one secret and nothing else.
resource "google_service_account" "nodes" {
  account_id   = "${var.cluster_name}-nodes"
  display_name = "Kubex k3s nodes"
}

# Created empty. Add the value by hand so it never lands in Terraform state.
resource "google_secret_manager_secret" "app" {
  secret_id = "kubex-app-secret"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_iam_member" "nodes_read" {
  secret_id = google_secret_manager_secret.app.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.nodes.email}"
}
