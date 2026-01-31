# Bridge Application Dockerfile

FROM python:3.10-slim

WORKDIR /app

# Install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY app.py .

# Environment variables (defaults)
ENV ENABLE_PUBSUB=false
ENV AWS_REGION=us-east-1

CMD ["python", "app.py"]
