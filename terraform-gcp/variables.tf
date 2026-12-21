variable "project_id" {
  description = "GCP project to deploy into"
  type        = string
}

variable "region" {
  description = "GCP region (Singapore)"
  type        = string
  default     = "asia-southeast1"
}

variable "zone" {
  description = "Zone for all VMs"
  type        = string
  default     = "asia-southeast1-b"
}

variable "cluster_name" {
  description = "Name prefix for all cluster resources"
  type        = string
  default     = "kubex-k3s"
}

variable "machine_type" {
  description = "VM size for all nodes (2 vCPU, 4 GB)"
  type        = string
  default     = "e2-medium"
}

variable "agent_count" {
  description = "Number of k3s agent (worker) nodes"
  type        = number
  default     = 2
}

variable "disk_size" {
  description = "Boot disk size (GB) per node"
  type        = number
  default     = 20
}

variable "subnet_cidr" {
  description = "Private IP range for the nodes"
  type        = string
  default     = "10.30.1.0/24"
}

variable "ssh_user" {
  description = "Linux user created on the VMs for SSH"
  type        = string
  default     = "ikhmal"
}

variable "ssh_public_key" {
  description = "Public SSH key (contents of the .pub file)"
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "Your own IP as x.x.x.x/32. Allowed to SSH and reach the k3s API."
  type        = string

  validation {
    condition     = var.ssh_allowed_cidr != "0.0.0.0/0"
    error_message = "Do not open SSH to the whole internet. Use your own IP/32."
  }
}
