import os
import json
import time
import logging
import boto3
from flask import Flask, jsonify
from botocore.exceptions import ClientError

# ------------------ CONFIG ------------------
AWS_REGION = "us-east-1"
SQS_ENDPOINT = os.getenv("SQS_ENDPOINT", "http://localstack:4566")

MAIN_QUEUE = "hybrid-cloud-queue"
DLQ_QUEUE = "hybrid-cloud-dlq"

# ------------------ LOGGING ------------------
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s"
)
logger = logging.getLogger(__name__)

# ------------------ AWS CLIENT ------------------
sqs = boto3.client(
    "sqs",
    region_name=AWS_REGION,
    endpoint_url=SQS_ENDPOINT,
    aws_access_key_id="test",
    aws_secret_access_key="test"
)

# ------------------ FLASK ------------------
app = Flask(__name__)

@app.route("/health", methods=["GET"])
def health():
    return jsonify({"status": "UP"}), 200

# ------------------ HELPERS ------------------
def get_or_create_queue(name):
    try:
        url = sqs.get_queue_url(QueueName=name)["QueueUrl"]
        logger.info(f"Queue ready: {name}")
        return url
    except sqs.exceptions.QueueDoesNotExist:
        logger.info(f"Creating queue: {name}")
        return sqs.create_queue(QueueName=name)["QueueUrl"]

def validate_schema(payload):
    required_fields = ["event_type", "source", "timestamp"]
    for field in required_fields:
        if field not in payload:
            raise ValueError(f"Missing {field}")

def send_to_dlq(dlq_url, message):
    sqs.send_message(
        QueueUrl=dlq_url,
        MessageBody=json.dumps(message)
    )
    logger.warning("Message sent to DLQ")

# ------------------ PROCESSING ------------------
def process_message(message, dlq_url):
    try:
        payload = json.loads(message["Body"])
        validate_schema(payload)

        logger.info(f"Processing event: {payload['event_type']}")
        time.sleep(1)  # simulate work

        logger.info("Message processed successfully")

    except Exception as e:
        logger.error(f"Processing failed: {e}")
        send_to_dlq(dlq_url, message["Body"])

# ------------------ POLLER ------------------
def poll_messages(main_url, dlq_url):
    logger.info("Polling started")
    while True:
        response = sqs.receive_message(
            QueueUrl=main_url,
            MaxNumberOfMessages=1,
            WaitTimeSeconds=10
        )

        for msg in response.get("Messages", []):
            process_message(msg, dlq_url)
            sqs.delete_message(
                QueueUrl=main_url,
                ReceiptHandle=msg["ReceiptHandle"]
            )

# ------------------ MAIN ------------------
if __name__ == "__main__":
    logger.info("🚀 Bridge service starting (Phase 8.3)")

    main_queue_url = get_or_create_queue(MAIN_QUEUE)
    dlq_queue_url = get_or_create_queue(DLQ_QUEUE)

    from threading import Thread
    Thread(target=poll_messages, args=(main_queue_url, dlq_queue_url), daemon=True).start()

    app.run(host="0.0.0.0", port=8081)
