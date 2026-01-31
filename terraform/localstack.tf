############################
# S3 Bucket
############################

resource "aws_s3_bucket" "hybrid_bucket" {
  bucket = "hybrid-cloud-bucket"

  tags = {
    Name        = "Hybrid Cloud Bucket"
    Environment = "LocalStack"
  }
}

############################
# SQS Queue (Allows S3 → SQS)
############################

resource "aws_sqs_queue" "data_processing_queue" {
  name = "data-processing-queue"

  visibility_timeout_seconds = 30

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "s3.amazonaws.com"
        }
        Action   = "sqs:SendMessage"
        Resource = "*"
        Condition = {
          ArnLike = {
            "aws:SourceArn" = "arn:aws:s3:::hybrid-cloud-bucket"
          }
        }
      }
    ]
  })

  tags = {
    Name        = "Data Processing Queue"
    Environment = "LocalStack"
  }
}

############################
# DynamoDB Table
############################

resource "aws_dynamodb_table" "processed_records" {
  name         = "processed-records"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "recordId"

  attribute {
    name = "recordId"
    type = "S"
  }

  tags = {
    Name        = "Processed Records Table"
    Environment = "LocalStack"
  }
}

############################
# S3 → SQS Notification
############################

resource "aws_s3_bucket_notification" "s3_to_sqs" {
  bucket = aws_s3_bucket.hybrid_bucket.id

  queue {
    queue_arn = aws_sqs_queue.data_processing_queue.arn
    events    = ["s3:ObjectCreated:*"]
  }

  depends_on = [
    aws_sqs_queue.data_processing_queue
  ]
}
