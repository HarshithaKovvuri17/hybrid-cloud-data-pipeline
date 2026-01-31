output "pubsub_topic" {
  value = google_pubsub_topic.bridge_topic.name
}

output "cloud_sql_instance" {
  value = google_sql_database_instance.postgres.connection_name
}

output "cloud_function" {
  value = google_cloudfunctions2_function.processor.name
}
