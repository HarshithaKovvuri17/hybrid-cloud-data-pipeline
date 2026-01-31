variable "gcp_project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "gcp_region" {
  description = "GCP Region"
  type        = string
  default     = "us-central1"
}

variable "pubsub_topic_name" {
  default = "hybrid-cloud-topic"
}

variable "db_instance_name" {
  default = "hybrid-cloud-sql"
}

variable "db_name" {
  default = "events_db"
}

variable "db_user" {
  default = "event_user"
}

variable "db_password" {
  sensitive = true
}
