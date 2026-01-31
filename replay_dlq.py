import boto3
import json

SQS_ENDPOINT = "http://localhost:4566"
REGION = "us-east-1"

MAIN_QUEUE = "hybrid-cloud-queue"
DLQ_QUEUE = "hybrid-cloud-dlq"

sqs = boto3.client(
    "sqs",
    region_name=REGION,
    endpoint_url=SQS_ENDPOINT,
    aws_access_key_id="test",
    aws_secret_access_key="test"
)

main_url = sqs.get_queue_url(QueueName=MAIN_QUEUE)["QueueUrl"]
dlq_url = sqs.get_queue_url(QueueName=DLQ_QUEUE)["QueueUrl"]

while True:
    resp = sqs.receive_message(
        QueueUrl=dlq_url,
        MaxNumberOfMessages=1,
        WaitTimeSeconds=5
    )

    messages = resp.get("Messages", [])
    if not messages:
        print("DLQ empty")
        break

    for msg in messages:
        print("Replaying message:", msg["Body"])

        sqs.send_message(
            QueueUrl=main_url,
            MessageBody=msg["Body"]
        )

        sqs.delete_message(
            QueueUrl=dlq_url,
            ReceiptHandle=msg["ReceiptHandle"]
        )