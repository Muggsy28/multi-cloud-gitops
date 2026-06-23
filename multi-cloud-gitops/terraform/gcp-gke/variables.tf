variable "project_id" {
  description = "GCP project ID. Required — no default."
  type        = string
}

variable "region" {
  description = "GCP region for the cluster and network."
  type        = string
  default     = "us-central1"
}

variable "cluster_name" {
  description = "Name of the GKE cluster."
  type        = string
  default     = "gitops-gcp"
}

variable "node_machine_type" {
  description = "Machine type for GKE nodes."
  type        = string
  default     = "e2-standard-2"
}

variable "node_min_count" {
  description = "Minimum nodes per zone (autoscaling)."
  type        = number
  default     = 1
}

variable "node_max_count" {
  description = "Maximum nodes per zone (autoscaling)."
  type        = number
  default     = 3
}
