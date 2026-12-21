terraform {
  required_version = ">= 1.5"

  # State lives in a Cloud Storage bucket, created once by hand
  # before "terraform init".
  backend "gcs" {
    bucket = "kubex-tfstate-490214356297"
    prefix = "k3s"
  }

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}
