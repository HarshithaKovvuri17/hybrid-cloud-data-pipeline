# ☁️ HYBRID CLOUD DATA PIPELINE (AWS -> GCP)


### 📁 PROJECT STRUCTURE
-------------------
```
hybrid-cloud-pipeline/
│
├── 🐳 docker-compose.yml
├── 🐳 Dockerfile
├── 📘 README.md
├── 📤 submission.json
├── ⚙️ .env.example
│
├── 🌍 terraform/
│   ├── providers.tf
│   ├── variables.tf
│   ├── localstack.tf
│   ├── gcp_pubsub.tf
│   ├── gcp_sql.tf
│   ├── gcp_function.tf
│   └── outputs.tf
│
├── 🧠 src/
│   ├── 🌉 bridge/
│   │   ├── bridge.py
│   │   └── requirements.txt
│   │
│   └── ⚡ processor_function/
│       ├── main.py
│       ├── requirements.txt
│       └── function.tfignore
│
└── 🧪 test-event.json
```

### 📌 PROJECT OVERVIEW
------------------
This project implements a **Hybrid Cloud Data Pipeline** that integrates  
🟧 AWS services (via LocalStack) with ☁️ Google Cloud Platform (GCP)  
using 🐍 Python, 🐳 Docker, and 🏗️ Terraform.

The pipeline captures events from an 🪣 S3 bucket, forwards them through  
📨 SQS, processes them using a custom 🌉 Bridge service, publishes messages  
to 📡 Google Pub/Sub, and finally stores processed data in:

- 🗄️ Cloud SQL (PostgreSQL)
- 📦 DynamoDB


###  🏗️ ARCHITECTURE
---------------
```
🪣 AWS S3 (LocalStack)
        |
        v
📨 AWS SQS Queue
        |
        v
🌉 Bridge Application (Python + Docker)
        |
        v
📡 Google Pub/Sub
        |
        v
⚡ Google Cloud Function
        |--> 🗄️ Cloud SQL (PostgreSQL)
        |--> 📦 DynamoDB
```

### 🧰 TECHNOLOGY STACK
------------------
- 🐍 Programming Language : Python 3.10
- 🐳 Containerization    : Docker, Docker Compose
- 🧪 AWS Simulation      : LocalStack
- 📡 AWS SDK             : boto3
- 📨 Messaging           : AWS SQS, Google Pub/Sub
- ⚡ Cloud Functions     : Python
- 🗄️ Relational Database : Cloud SQL (PostgreSQL)
- 📦 NoSQL Store         : DynamoDB
- 🏗️ Infrastructure IaC : Terraform


### 🌉 BRIDGE APPLICATION
--------------------
The Bridge service is a Python application running inside a Docker container.

🎯 Responsibilities:
- 📥 Poll messages from AWS SQS
- ✅ Validate incoming event payloads
- 📤 Publish valid messages to Google Pub/Sub
- 🔁 Retry failed messages
- 🚫 Send invalid messages to a Dead Letter Queue (DLQ)
- ❤️ Expose a health endpoint


### ❤️ HEALTH ENDPOINT
------------------
Endpoint:
http://localhost:8081/health

Response:
{
  "status": "UP"
}


### 📄 EVENT FORMAT
---------------
{
  "event_type": "s3_object_created",
  "source": "s3",
  "timestamp": "2026-01-30T10:30:00Z"
}

⚠️ If event_type is missing:
- 🔁 Retries occur
- 🚫 Message is sent to DLQ


### 🔄 END-TO-END FLOW
-----------------
1️⃣ JSON file uploaded to S3 bucket (LocalStack)  
2️⃣ S3 triggers SQS message  
3️⃣ Bridge polls SQS  
4️⃣ Bridge publishes message to Pub/Sub  
5️⃣ Cloud Function processes the message  
6️⃣ Data stored in:
   - 🗄️ Cloud SQL (PostgreSQL)
   - 📦 DynamoDB


### ▶️ HOW TO RUN
-------------
docker compose up --build -d

terraform init
terraform validate
terraform apply


### ✅ VALIDATION CHECKLIST
----------------------
✔️ Bridge container running  
✔️ LocalStack healthy  
✔️ SQS queues created  
✔️ Pub/Sub topic exists  
✔️ Cloud Function deployed  
✔️ Cloud SQL database reachable  
✔️ DynamoDB table populated  
✔️ /health endpoint returns UP  


### 📞 CONTACT
----------
👩‍💻 Name   : Kovvuri Harshitha  
📧 Email  : harshitahanisha@gmail.com  
🔗 GitHub : https://github.com/HarshithaKovvuri17/hybrid-cloud-data-pipeline.git
