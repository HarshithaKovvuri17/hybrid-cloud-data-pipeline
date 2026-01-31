#############################################
# GCP CLOUD FUNCTION (GEN 2) + SUPPORTING RESOURCES
#############################################

/*
This file does the following:

1. Creates a GCS bucket to store Cloud Function source code
2. Zips the processor_function source
3. Uploads the ZIP to GCS
4. Deploys a Gen2 Cloud Function
5. Subscribes the function to Pub/Sub
*/

#############################################
# 1️⃣ GCS BUCKET FOR FUNCTION SOURCE
#############################################

resource "google_storage_bucket" "function_bucket" {
  name     = "${var.gcp_project_id}-function-bucket"
  location = var.gcp_region

  uniform_bucket_level_access = true
  force_destroy               = true
}

#############################################
# 2️⃣ ZIP CLOUD FUNCTION SOURCE CODE
#############################################

data "archive_file" "function_zip" {
  type        = "zip"
  source_dir  = "../src/processor_function"
  output_path = "../build/processor_function.zip"
}

#############################################
# 3️⃣ UPLOAD ZIP TO GCS
#############################################

resource "google_storage_bucket_object" "function_zip" {
  name   = "processor_function.zip"
  bucket = google_storage_bucket.function_bucket.name
  source = data.archive_file.function_zip.output_path
}

#############################################
# 4️⃣ CLOUD FUNCTION (GEN 2)
#############################################

resource "google_cloudfunctions2_function" "processor" {
  name     = "hybrid-cloud-processor"
  location = var.gcp_region

  ###########################################
  # Build Configuration
  ###########################################

  build_config {
    runtime     = "python310"
    entry_point = "process_event"

    source {
      storage_source {
        bucket = google_storage_bucket.function_bucket.name
        object = google_storage_bucket_object.function_zip.name
      }
    }
  }

  ###########################################
  # Service Configuration
  ###########################################

  service_config {
    available_memory = "256M"
    timeout_seconds  = 60

    environment_variables = {
      DB_NAME     = var.db_name
      DB_USER     = var.db_user
      DB_PASSWORD = var.db_password
      DB_INSTANCE = google_sql_database_instance.postgres.connection_name
    }
  }

  ###########################################
  # Pub/Sub Trigger
  ###########################################

  event_trigger {
    event_type   = "google.cloud.pubsub.topic.v1.messagePublished"
    pubsub_topic = google_pubsub_topic.bridge_topic.id
    retry_policy = "RETRY_POLICY_RETRY"
  }
}
