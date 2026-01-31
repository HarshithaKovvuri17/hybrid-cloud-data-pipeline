resource "google_pubsub_topic" "bridge_topic" {
  name = var.pubsub_topic_name
}

resource "google_pubsub_subscription" "bridge_subscription" {
  name  = "${var.pubsub_topic_name}-sub"
  topic = google_pubsub_topic.bridge_topic.name

  ack_deadline_seconds = 20
}
